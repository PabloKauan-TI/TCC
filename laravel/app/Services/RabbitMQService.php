<?php

namespace App\Services;

use Illuminate\Support\Facades\Log;
use PhpAmqpLib\Channel\AMQPChannel;
use PhpAmqpLib\Connection\AMQPStreamConnection;
use PhpAmqpLib\Message\AMQPMessage;

class RabbitMQService
{
    protected AMQPChannel $channel;

    public function __construct()
    {
        $connection = new AMQPStreamConnection(
            env('RABBITMQ_HOST'),
            env('RABBITMQ_PORT'),
            env('RABBITMQ_USER'),
            env('RABBITMQ_PASSWORD'),
            env('RABBITMQ_VHOST')
        );

        $this->channel = $connection->channel();
    }

    public function publish(string $topic, array $payload): void
    {
        $msg = new AMQPMessage(
            json_encode($payload),
            [
                'content_type' => 'application/json',
                'delivery_mode' => AMQPMessage::DELIVERY_MODE_PERSISTENT
            ]
        );

        $this->channel->basic_publish(
            $msg,
            'amq.topic',     // exchange usado pelo MQTT bridge
            $topic           // ex: terminal.AA:BB:CC
        );
    }

    public function consumeTopic(string $queue, string $topic, callable $callback): void
    {
        $this->channel->queue_declare($queue, false, true, false, false);

        $this->channel->queue_bind(
            $queue,
            'amq.topic',
            $topic
        );

        $this->channel->basic_qos(null, 1, null);

        $this->channel->basic_consume(
            $queue,
            '',
            false,
            false,
            false,
            false,
            function (AMQPMessage $message) use ($callback) {
                try {
                    $body = $message->getBody();
                    $payload = json_decode($body, true);

                    Log::channel('stderr')->debug('RabbitMQ mensagem entregue ao consumer', [
                        'routing_key' => $message->getRoutingKey(),
                        'body_raw' => $body,
                        'payload' => $payload,
                        'json_error' => json_last_error_msg(),
                    ]);

                    $callback($payload, $message);

                    $message->ack();
                } catch (\Throwable $e) {
                    Log::channel('stderr')->error('Erro ao processar mensagem RabbitMQ', [
                        'routing_key' => $message->getRoutingKey(),
                        'body_raw' => $message->getBody(),
                        'exception' => get_class($e),
                        'message' => $e->getMessage(),
                    ]);

                    report($e);

                    $message->nack(false, true);
                }
            }
        );

        while ($this->channel->is_consuming()) {
            $this->channel->wait();
        }
    }
}
