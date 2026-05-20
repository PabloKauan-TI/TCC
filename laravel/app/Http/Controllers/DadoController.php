<?php

namespace App\Http\Controllers;

use App\Services\DadoService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use OpenApi\Attributes as OA;

class DadoController extends Controller
{
    private DadoService $DadoService;

    public function __construct(DadoService $DadoService)
    {
        $this->DadoService = $DadoService;
    }

    #[OA\Post(
        path: '/dado',
        summary: 'Create a new dado',
        description: 'Creates a new dado with the specified data',
        tags: ['Dado'],
        security: [['sanctum' => []]],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\MediaType(
                mediaType: 'application/json',
                schema: new OA\Schema(
                    ref: '#/components/schemas/Dado'
                )
            )
        ),
        responses: [
            new OA\Response(
                response: 201,
                description: 'Dado created successfully',
                content: new OA\MediaType(
                    mediaType: 'application/json',
                    schema: new OA\Schema(
                        ref: '#/components/schemas/Dado'
                    )
                )
            ),
            new OA\Response(
                response: 422,
                description: 'Validation failed'
            )
        ]
    )]
    public function store(Request $request)
    {
        $data = $request->validate(
            [
                'aparelho_id' => 'required|integer|exists:aparelhos,id',
                'terminal_id' => 'required|integer|exists:terminals,id',
                'data' => 'required|dateTime',
                'power' => 'required|numeric|decimal:3',
                'voltage' => 'required|numeric|decimal:3',
                'current' => 'required|numeric|decimal:3',
                'energy' => 'required|numeric|decimal:3',
                'frequency' => 'required|numeric|decimal:3',
                'pf' => 'required|numeric|decimal:3',
            ]
        );

        return $this->DadoService->createDado($data);
    }

    #[OA\Get(
        path: '/dado/consumo-setor',
        summary: 'Get consumo por dia e hora dos aparelhos do setor',
        description: 'Returns the consumo por dia e hora dos aparelhos do setor for the specified setor and date range',
        tags: ['Dado'],
        security: [['sanctum' => []]],
        parameters: [
            new OA\Parameter(
                name: 'setor_id',
                in: 'query',
                required: true,
                schema: new OA\Schema(type: 'integer')
            ),
            new OA\Parameter(
                name: 'dataInicial',
                in: 'query',
                required: false,
                schema: new OA\Schema(type: 'string', format: 'date')
            ),
            new OA\Parameter(
                name: 'dataFinal',
                in: 'query',
                required: false,
                schema: new OA\Schema(type: 'string', format: 'date')
            )
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Consumo por dia e hora dos aparelhos do setor retrieved successfully',
                content: new OA\MediaType(
                    mediaType: 'application/json',
                    schema: new OA\Schema(
                        type: 'object',
                        properties: [
                            new OA\Property(
                                property: 'setor_id',
                                type: 'integer'
                            ),
                            new OA\Property(
                                property: 'data_inicial',
                                type: 'string',
                                format: 'date'
                            ),
                            new OA\Property(
                                property: 'data_final',
                                type: 'string',
                                format: 'date'
                            ),
                            new OA\Property(
                                property: 'aparelhos',
                                type: 'array',
                                items: new OA\Items(
                                    type: 'object',
                                    properties: [
                                        new OA\Property(
                                            property: 'aparelho_id',
                                            type: 'integer'
                                        ),
                                        new OA\Property(
                                            property: 'aparelho',
                                            type: 'string'
                                        ),
                                        new OA\Property(
                                            property: 'consumo_total',
                                            type: 'number',
                                        ),
                                        new OA\Property(
                                            property: 'dias',
                                            type: 'array',
                                            items: new OA\Items(
                                                type: 'object',
                                                properties: [
                                                    new OA\Property(
                                                        property: 'data',
                                                        type: 'string',
                                                        format: 'date'
                                                    ),
                                                    new OA\Property(
                                                        property: 'consumo_total',
                                                        type: 'number',
                                                    ),
                                                    new OA\Property(
                                                        property: 'horas',
                                                        type: 'array',
                                                        items: new OA\Items(
                                                            type: 'object',
                                                            properties: [
                                                                new OA\Property(
                                                                    property: 'hora',
                                                                    type: 'integer'
                                                                ),
                                                                new OA\Property(
                                                                    property: 'consumo',
                                                                    type: 'number',
                                                                ),
                                                                new OA\Property(
                                                                    property: 'potencia_media',
                                                                    type: 'number',
                                                                ),
                                                                new OA\Property(
                                                                    property: 'leituras',
                                                                    type: 'integer'
                                                                ),
                                                            ]
                                                        )
                                                    ),
                                                ]
                                            )
                                        )
                                    ]
                                )
                            )
                        ]
                    )
                )
            ),
            new OA\Response(
                response: 401,
                description: "Unauthorized"
            ),
            new OA\Response(
                response: 422,
                description: "Validation error",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(property: "message", type: "string"),
                        new OA\Property(
                            property: "errors",
                            type: "object"
                        )
                    ]
                )
            ),
            new OA\Response(
                response: 404,
                description: "Setor not found"
            )
        ]
    )]
    public function getConsumoDoSetor(Request $request)
    {
        $data = $request->validate([
            'setor_id' => 'required|integer|exists:terminals,id',
            'dataInicial' => 'sometimes|date',
            'dataFinal' => 'sometimes|date|after_or_equal:dataInicial',
        ]);
        return $this->DadoService->getConsumoPorDiaHoraDosAparelhosDoSetor($data['setor_id'], $data['dataInicial'] ?? null, $data['dataFinal'] ?? null);
    }

    #[OA\Get(
        path: '/dado/dataset',
        summary: 'Download dataset CSV',
        description: 'Downloads a CSV file with all measurement data, including setor name, terminal data and aparelho information.',
        security: [["sanctum" => []]],
        tags: ['Dado'],
        parameters: [
            new OA\Parameter(
                name: 'dataInicial',
                in: 'query',
                required: false,
                description: 'Start date filter',
                schema: new OA\Schema(
                    type: 'string',
                    format: 'date-time',
                    example: '2026-05-01 00:00:00'
                )
            ),
            new OA\Parameter(
                name: 'dataFinal',
                in: 'query',
                required: false,
                description: 'End date filter',
                schema: new OA\Schema(
                    type: 'string',
                    format: 'date-time',
                    example: '2026-05-13 23:59:59'
                )
            )
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: 'CSV dataset downloaded successfully',
                content: new OA\MediaType(
                    mediaType: 'text/csv',
                    schema: new OA\Schema(
                        type: 'string',
                        format: 'binary'
                    )
                )
            ),
            new OA\Response(
                response: 401,
                description: 'Unauthorized'
            )
        ]
    )]
    public function baixarDataset(Request $request)
    {
        $data = $request->validate([
            'dataInicial' => 'sometimes|date',
            'dataFinal' => 'sometimes|date|after_or_equal:dataInicial',
        ]);

        return $this->DadoService->exportarCsvDadosGerais(
            $data['dataInicial'] ?? null,
            $data['dataFinal'] ?? null
        );
    }
}
