<?php

namespace App\Services;

use App\Models\Aparelho;
use App\Models\Dado;
use App\Models\Setor;
use App\Models\Terminal;
use Carbon\CarbonInterface;
use Illuminate\Support\Facades\Auth;
use Symfony\Component\HttpFoundation\StreamedResponse;

class DadoService
{
    private SetorService $setorService;
    private TerminalService $terminalService;

    public function __construct(SetorService $setorService, TerminalService $terminalService)
    {
        $this->setorService = $setorService;
        $this->terminalService = $terminalService;
    }

    public function index()
    {
        $user = Auth::user();
        $dados = Dado::where('user_id', $user->id)->get();
        return $dados;
    }

    public function createDado(array $data)
    {
        return Dado::create($data);
    }

    public function getDadosByTerminal(int $terminalId)
    {
        return Dado::where('terminal_id', $terminalId)->get();
    }

    public function getDadosByAparelho(int $aparelhoId)
    {
        return Dado::where('aparelho_id', $aparelhoId)->get();
    }

    public function getDadosBySetor(int $setorId)
    {
        $terminals = $this->terminalService->getTerminalsBySetor($setorId);
        $terminalIds = $terminals->pluck('id');
        return Dado::whereIn('terminal_id', $terminalIds)->get();
    }

    public function getConsumoPorDiaHoraDosAparelhosDoSetor(
        int $setorId,
        ?string $dataInicial = null,
        ?string $dataFinal = null
    ): array {
        $user = Auth::user();
        $dadoTable = (new Dado())->getTable();
        $terminalTable = (new Terminal())->getTable();
        $aparelhoTable = (new Aparelho())->getTable();

        $query = Dado::query()
            ->join($terminalTable, "{$terminalTable}.id", '=', "{$dadoTable}.terminal_id")
            ->leftJoin($aparelhoTable, "{$aparelhoTable}.id", '=', "{$dadoTable}.aparelho_id")
            ->where("{$terminalTable}.setor_id", $setorId)
            ->selectRaw("
                {$dadoTable}.aparelho_id,
                {$aparelhoTable}.name as aparelho,
                {$dadoTable}.data,
                DATE({$dadoTable}.data) as dia,
                HOUR({$dadoTable}.data) as hora,
                {$dadoTable}.energy as consumo,
                {$dadoTable}.power
            ")
            ->orderBy("{$aparelhoTable}.name")
            ->orderBy("{$dadoTable}.data")
            ->orderBy("{$dadoTable}.id");

        if ($user) {
            $query->where("{$terminalTable}.user_id", $user->id);
        }

        if ($dataInicial) {
            $query->where("{$dadoTable}.data", '>=', $dataInicial);
        }

        if ($dataFinal) {
            $dataFinalQuery = strlen($dataFinal) === 10 ? $dataFinal . ' 23:59:59' : $dataFinal;
            $query->where("{$dadoTable}.data", '<=', $dataFinalQuery);
        }

        $registros = $query->get();

        $aparelhos = $registros
            ->groupBy('aparelho_id')
            ->map(function ($registrosDoAparelho) {
                $primeiroRegistro = $registrosDoAparelho->first();
                $ultimaLeituraDoAparelho = $registrosDoAparelho->last();

                return [
                    'aparelho_id' => $primeiroRegistro->aparelho_id,
                    'aparelho' => $primeiroRegistro->aparelho,
                    'consumo_total' => round((float) $ultimaLeituraDoAparelho->consumo, 3),
                    'dias' => $registrosDoAparelho
                        ->groupBy('dia')
                        ->map(function ($registrosDoDia, $dia) {
                            $ultimaLeituraDoDia = $registrosDoDia->last();

                            return [
                                'data' => $dia,
                                'consumo_total' => round((float) $ultimaLeituraDoDia->consumo, 3),
                                'horas' => $registrosDoDia
                                    ->groupBy('hora')
                                    ->map(function ($registrosDaHora, $hora) {
                                        $ultimaLeituraDaHora = $registrosDaHora->last();

                                        return [
                                            'hora' => (int) $hora,
                                            'consumo' => round((float) $ultimaLeituraDaHora->consumo, 3),
                                            'potencia_media' => round((float) $registrosDaHora->avg('power'), 3),
                                            'leituras' => $registrosDaHora->count(),
                                        ];
                                    })
                                    ->values()
                                    ->all(),
                            ];
                        })
                        ->values()
                        ->all(),
                ];
            })
            ->values()
            ->all();

        return [
            'setor_id' => $setorId,
            'data_inicial' => $dataInicial,
            'data_final' => $dataFinal,
            'aparelhos' => $aparelhos,
        ];
    }

    public function exportarCsvDadosGerais(
        ?string $dataInicial = null,
        ?string $dataFinal = null
    ): StreamedResponse {
        $user = Auth::user();
        $dadoTable = (new Dado())->getTable();
        $terminalTable = (new Terminal())->getTable();
        $aparelhoTable = (new Aparelho())->getTable();
        $setorTable = (new Setor())->getTable();

        $query = Dado::query()
            ->join($terminalTable, "{$terminalTable}.id", '=', "{$dadoTable}.terminal_id")
            ->leftJoin($aparelhoTable, "{$aparelhoTable}.id", '=', "{$dadoTable}.aparelho_id")
            ->leftJoin($setorTable, "{$setorTable}.id", '=', "{$terminalTable}.setor_id")
            ->select([
                "{$dadoTable}.id",
                "{$setorTable}.name as setor",
                "{$terminalTable}.name as terminal",
                "{$terminalTable}.mac",
                "{$aparelhoTable}.id as aparelho_id",
                "{$aparelhoTable}.name as aparelho_nome",
                "{$aparelhoTable}.marca as aparelho_marca",
                "{$aparelhoTable}.power as aparelho_power",
                "{$aparelhoTable}.voltage as aparelho_voltage",
                "{$dadoTable}.data",
                "{$dadoTable}.power",
                "{$dadoTable}.voltage",
                "{$dadoTable}.current",
                "{$dadoTable}.energy",
                "{$dadoTable}.frequency",
                "{$dadoTable}.pf",
            ])
            ->orderBy("{$dadoTable}.data");

        if ($user) {
            $query->where("{$terminalTable}.user_id", $user->id);
        }

        if ($dataInicial) {
            $query->where("{$dadoTable}.data", '>=', $dataInicial);
        }

        if ($dataFinal) {
            $dataFinalQuery = strlen($dataFinal) === 10 ? $dataFinal . ' 23:59:59' : $dataFinal;
            $query->where("{$dadoTable}.data", '<=', $dataFinalQuery);
        }

        $filename = 'dados-gerais-' . now()->format('Y-m-d-H-i-s') . '.csv';

        return response()->streamDownload(function () use ($query) {
            $arquivo = fopen('php://output', 'w');

            fwrite($arquivo, "\xEF\xBB\xBF");

            fputcsv($arquivo, [
                'id',
                'setor',
                'terminal',
                'mac',
                'aparelho_id',
                'aparelho_nome',
                'aparelho_marca',
                'aparelho_power',
                'aparelho_voltage',
                'data',
                'power',
                'voltage',
                'current',
                'energy',
                'frequency',
                'pf',
            ]);

            foreach ($query->cursor() as $dado) {
                $data = $dado->data instanceof CarbonInterface
                    ? $dado->data->format('Y-m-d H:i:s')
                    : $dado->data;

                fputcsv($arquivo, [
                    $dado->id,
                    $dado->setor,
                    $dado->terminal,
                    $dado->mac,
                    $dado->aparelho_id,
                    $dado->aparelho_nome,
                    $dado->aparelho_marca,
                    $dado->aparelho_power,
                    $dado->aparelho_voltage,
                    $data,
                    $dado->power,
                    $dado->voltage,
                    $dado->current,
                    $dado->energy,
                    $dado->frequency,
                    $dado->pf,
                ]);
            }

            fclose($arquivo);
        }, $filename, [
            'Content-Type' => 'text/csv; charset=UTF-8',
        ]);
    }

    public function estruturaDadosWithSetor()
    {
        $user = Auth::user();
        $dados = Dado::where('user_id', $user->id)->get();

        $setores = $this->setorService->getSetoresByUser($user->id);
        $dadosEstruturados = [];

        foreach ($setores as $setor) {
            $dadosDoSetor = array_filter($dados, function ($dado) use ($setor) {
                return $dado->terminal->setor_id === $setor->id;
            });

            if (!empty($dadosDoSetor)) {
                $dadosEstruturados[] = [
                    'setor' => $setor,
                    'dados' => array_values($dadosDoSetor)
                ];
            }
        }

        return $dadosEstruturados;
    }
}
