<?php

namespace App\Console\Commands;

use App\Models\Terminal;
use App\Services\DadoService;
use App\Services\RabbitMQService;
use Carbon\Carbon;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Log;
use PhpAmqpLib\Message\AMQPMessage;
use Throwable;

class ConsumeMqttQueue extends Command
{
    protected $signature = 'mqtt:consume';
    protected $description = 'Consume MQTT messages from RabbitMQ';

    /**
     * Cache em memória para evitar consultas desnecessárias de terminais e mitigar gargalo de I/O
     * @var array<string, Terminal>
     */
    protected array $terminalCache = [];

    protected function getTerminal(?int $terminalId, ?string $mac): ?Terminal
    {
        $cacheKey = $terminalId ? "id_{$terminalId}" : ($mac ? "mac_{$mac}" : null);
        if ($cacheKey && isset($this->terminalCache[$cacheKey])) {
            return $this->terminalCache[$cacheKey];
        }

        $terminal = null;
        if ($terminalId) {
            $terminal = Terminal::find($terminalId);
        } elseif ($mac) {
            $terminal = Terminal::where('mac', $mac)->first();
        }

        if ($terminal) {
            if ($terminal->id) {
                $this->terminalCache["id_{$terminal->id}"] = $terminal;
            }
            if ($terminal->mac) {
                $this->terminalCache["mac_{$terminal->mac}"] = $terminal;
            }
        }

        return $terminal;
    }

    
    public function handle(RabbitMQService $rabbitMQService, DadoService $dadoService): int
    {
        $queue = env('RABBITMQ_QUEUE', 'mqtt.dados');
        $topic = env('RABBITMQ_MQTT_TOPIC', 'energy.*');

        $this->info("Waiting for MQTT messages on queue [{$queue}] and topic [{$topic}]...");
        Log::channel('stderr')->info('MQTT consumer iniciado', [
            'queue' => $queue,
            'topic' => $topic,
        ]);

        $rabbitMQService->consumeTopic($queue, $topic, function (?array $payload, AMQPMessage $msg) use ($dadoService) {
            $this->info('Received message');

            $routingKey = $msg->getRoutingKey(); // energy.AA:BB:CC
            [, $mac] = array_pad(explode('.', $routingKey, 2), 2, null);

            Log::channel('stderr')->debug('MQTT mensagem recebida no consumer', [
                'routing_key' => $routingKey,
                'mac_extraido' => $mac,
                'payload' => $payload,
                'body_raw' => $msg->getBody(),
            ]);

            if (!is_array($payload)) {
                Log::channel('stderr')->warning('MQTT payload invalido ou JSON nao decodificado', [
                    'routing_key' => $routingKey,
                    'body_raw' => $msg->getBody(),
                ]);

                return;
            }

            $terminalIdPayload = isset($payload['terminal_id']) ? (int) $payload['terminal_id'] : null;
            $terminal = $this->getTerminal($terminalIdPayload, $mac);

            Log::channel('stderr')->debug('MQTT resultado da busca do terminal', [
                'terminal_id_payload' => $terminalIdPayload,
                'mac' => $mac,
                'terminal_encontrado' => (bool) $terminal,
                'terminal_model_id' => $terminal?->id,
            ]);

            if (!$terminal) {
                Log::channel('stderr')->warning('Terminal nao encontrado para a medicao MQTT', [
                    'terminal_id_payload' => $terminalIdPayload,
                    'mac' => $mac,
                    'routing_key' => $routingKey,
                    'payload' => $payload,
                ]);

                $this->warning('Terminal nao encontrado para a medicao', [
                    'mac' => $mac,
                    'routing_key' => $routingKey,
                    'payload' => $payload,
                ]);

                return;
            }

            $dataMedicao = $payload['data'] ?? now();

            if (is_string($dataMedicao)) {
                try {
                    $dataMedicao = Carbon::createFromFormat('d/m/Y H:i:s', $dataMedicao);
                } catch (Throwable) {
                    $dataMedicao = Carbon::parse($dataMedicao);
                }
            }

            $data = [
                'terminal_id' => $terminal->id,
                'aparelho_id' => $terminal->aparelho_id,
                'data' => $dataMedicao,
                'power' => $payload['power'] ?? $payload['potencia'] ?? 0,
                'voltage' => $payload['voltage'] ?? $payload['tensao'] ?? 0,
                'current' => $payload['current'] ?? $payload['corrente'] ?? $payload['ampere'] ?? 0,
                'energy' => $payload['energy'] ?? $payload['consumo'] ?? 0,
                'frequency' => $payload['frequency'] ?? $payload['frequencia'] ?? 0,
                'pf' => $payload['pf'] ?? $payload['fator_potencia'] ?? 0,
            ];

            Log::channel('stderr')->debug('MQTT dados preparados para salvar', [
                'routing_key' => $routingKey,
                'terminal_model_id' => $terminal->id,
                'aparelho_id' => $terminal->aparelho_id,
                'data' => $data,
            ]);

            try {
                $dado = $dadoService->createDado($data);
            } catch (Throwable $e) {
                Log::channel('stderr')->error('Erro ao salvar medicao MQTT no banco', [
                    'routing_key' => $routingKey,
                    'payload' => $payload,
                    'data' => $data,
                    'exception' => get_class($e),
                    'message' => $e->getMessage(),
                ]);

                throw $e;
            }

            $this->info('Medicao salva com sucesso', [
                'mac' => $mac,
                'data' => $data,
            ]);

            Log::channel('stderr')->info('Medicao MQTT salva com sucesso', [
                'dado_id' => $dado->id,
                'routing_key' => $routingKey,
                'terminal_id' => $terminal->id,
                'aparelho_id' => $terminal->aparelho_id,
            ]);
        });

        return self::SUCCESS;
    }
}
