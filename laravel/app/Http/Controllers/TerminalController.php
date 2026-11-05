<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Dado;
use App\Services\TerminalService;
use OpenApi\Attributes as OA;

class TerminalController extends Controller
{
    private TerminalService $terminalService;

    public function __construct(TerminalService $terminalService)
    {
        $this->terminalService = $terminalService;
    }

    #[OA\Get(
        path: "/api/terminals",
        summary: "Get all terminals",
        description: "Retrieve a list of all terminals for the authenticated user",
        security: [["sanctum" => []]],
        tags: ["Terminal"],
        responses: [
            new OA\Response(
                response: 200,
                description: "Successful response",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(
                            property: "terminals",
                            type: "array",
                            items: new OA\Items(ref: "#/components/schemas/Terminal")
                        )
                    ]
                )
            )
        ]
    )]
    public function index()
    {
        return response()->json([
            'terminals' => $this->terminalService->index()
        ], 200);
    }

    #[OA\Post(
        path: "/api/terminals",
        summary: "Create a new terminal",
        description: "Create a new terminal for the authenticated user",
        security: [["sanctum" => []]],
        tags: ["Terminal"],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "mac", type: "string"),
                    new OA\Property(property: "ssid", type: "string"),
                    new OA\Property(property: "password", type: "string"),
                    new OA\Property(property: "aparelho_id", type: "integer"),
                    new OA\Property(property: "setor_id", type: "integer")
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 201,
                description: "Successful response",
                content: new OA\JsonContent(ref: "#/components/schemas/Terminal")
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
                response: 401,
                description: "Unauthorized",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(property: "message", type: "string", example: "Unauthenticated.")
                    ]
                )
            )
        ]
    )]
    public function store(Request $request)
    {
        $data = $request->validate([
            'name' => 'required|string',
            'mac' => 'required|string|unique:terminals,mac',
            'ssid' => 'required|string',
            'password' => 'required|string',
            'aparelho_id' => 'required|integer',
            'setor_id' => 'required|integer'
        ]);

        $terminal = $this->terminalService->createTerminal($data);
        return response()->json($terminal, 201);
    }

    #[OA\Get(
        path: "/api/terminals/{id}",
        summary: "Get a terminal by ID",
        description: "Retrieve a specific terminal by its ID",
        security: [["sanctum" => []]],
        tags: ["Terminal"],
        parameters: [
            new OA\Parameter(
                name: "id",
                in: "path",
                description: "The ID of the terminal to retrieve",
                required: true,
                schema: new OA\Schema(type: "integer")
            )
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: "Successful response",
                content: new OA\JsonContent(ref: "#/components/schemas/Terminal")
            ),
            new OA\Response(
                response: 404,
                description: "Terminal not found",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(property: "message", type: "string", example: "Terminal not found.")
                    ]
                )
            ),
            new OA\Response(
                response: 401,
                description: "Unauthorized",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(property: "message", type: "string", example: "Unauthenticated.")
                    ]
                )
            )
        ]
    )]
    public function show(Int $id)
    {
        $terminal = $this->terminalService->getTerminalById($id);
        if (!$terminal) {
            return response()->json(['message' => 'Terminal not found.'], 404);
        }
        return response()->json($terminal, 200);
    }

    #[OA\Put(
        path: "/api/terminals/{id}",
        summary: "Update a terminal",
        description: "Update a specific terminal by its ID",
        security: [["sanctum" => []]],
        tags: ["Terminal"],
        parameters: [
            new OA\Parameter(
                name: "id",
                in: "path",
                description: "The ID of the terminal to update",
                required: true,
                schema: new OA\Schema(type: "integer")
            )
        ],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "mac", type: "string"),
                    new OA\Property(property: "ssid", type: "string"),
                    new OA\Property(property: "password", type: "string"),
                    new OA\Property(property: "aparelho_id", type: "integer"),
                    new OA\Property(property: "setor_id", type: "integer")
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: "Successful response",
                content: new OA\JsonContent(ref: "#/components/schemas/Terminal")
            ),
            new OA\Response(
                response: 404,
                description: "Terminal not found",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(property: "message", type: "string", example: "Terminal not found.")
                    ]
                )
            ),
            new OA\Response(
                response: 422,
                description: "Validation error",
                content: new OA\JsonContent(
                    type: "object",
                    properties:[
                        new OA\Property(property: "message", type:"string"),
                        new OA\Property(
                            property: "errors",
                            type: "object"
                        )
                    ]
                )
            ),
            new OA\Response(
                response: 401,
                description: "Unauthorized",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(property: "message", type: "string", example: "Unauthenticated.")
                    ]
                )
            )
        ]
    )]
    public function update(Request $request, int $id)
    {
        $data = $request->validate([
            'mac' => 'sometimes|string|unique:terminals,mac,' . $id,
            'ssid' => 'sometimes|string',
            'password' => 'sometimes|string',
            'aparelho_id' => 'sometimes|integer',
            'setor_id' => 'sometimes|integer'
        ]);

        $terminal = $this->terminalService->updateTerminal($data, $id);
        if (!$terminal) {
            return response()->json(['message' => 'Terminal not found.'], 404);
        }
        return response()->json($terminal, 200);
    }

    #[OA\Delete(
        path: "/api/terminals/{id}",
        summary: "Delete a terminal",
        description: "Delete a specific terminal by its ID",
        security: [["sanctum" => []]],
        tags: ["Terminal"],
        parameters: [
            new OA\Parameter(
                name: "id",
                in: "path",
                description: "The ID of the terminal to delete",
                required: true,
                schema: new OA\Schema(type: "integer")
            )
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: "Successful response",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(property: "message", type: "string", example: "Terminal deleted successfully.")
                    ]
                )
            ),
            new OA\Response(
                response: 404,
                description: "Terminal not found",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(property: "message", type: "string", example: "Terminal not found.")
                    ]
                )
            ),
            new OA\Response(
                response: 401,
                description: "Unauthorized",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(property: "message", type: "string", example: "Unauthenticated.")
                    ]
                )
            )
        ]
    )]
    public function destroy(int $id)
    {
        $this->terminalService->deleteTerminal($id);
        return response()->json(['message' => 'Terminal deleted successfully.'], 200);
    }

    #[OA\Get(
        path: "/api/terminals/{id}/dados",
        summary: "Get terminal metric readings",
        description: "Retrieve historical metric readings for a specific terminal",
        security: [["sanctum" => []]],
        tags: ["Terminal"],
        parameters: [
            new OA\Parameter(
                name: "id",
                in: "path",
                description: "The ID of the terminal",
                required: true,
                schema: new OA\Schema(type: "integer")
            ),
            new OA\Parameter(
                name: "dataInicial",
                in: "query",
                required: false,
                schema: new OA\Schema(type: "string")
            ),
            new OA\Parameter(
                name: "dataFinal",
                in: "query",
                required: false,
                schema: new OA\Schema(type: "string")
            ),
            new OA\Parameter(
                name: "limit",
                in: "query",
                required: false,
                schema: new OA\Schema(type: "integer")
            )
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: "Successful response"
            ),
            new OA\Response(
                response: 404,
                description: "Terminal not found"
            )
        ]
    )]
    public function getDados(Request $request, int $id)
    {
        $terminal = $this->terminalService->getTerminalById($id);
        if (!$terminal) {
            return response()->json(['message' => 'Terminal not found.'], 404);
        }

        $query = Dado::where('terminal_id', $id);

        if ($request->filled('dataInicial')) {
            $query->where('data', '>=', $request->query('dataInicial'));
        }
        if ($request->filled('dataFinal')) {
            $dataFinal = $request->query('dataFinal');
            $dataFinalQuery = strlen($dataFinal) === 10 ? $dataFinal . ' 23:59:59' : $dataFinal;
            $query->where('data', '<=', $dataFinalQuery);
        }

        $limit = min((int) $request->query('limit', 100), 500);
        $dados = $query->orderBy('data', 'desc')->limit($limit)->get();

        return response()->json([
            'terminal' => $terminal,
            'dados' => $dados,
        ], 200);
    }
}