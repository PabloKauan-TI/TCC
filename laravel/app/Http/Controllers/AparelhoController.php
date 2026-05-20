<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Services\AparelhoService;
use OpenApi\Attributes as OA;

class AparelhoController extends Controller
{
    private AparelhoService $AparelhoService;

    public function __construct(AparelhoService $AparelhoService)
    {
        $this->AparelhoService = $AparelhoService;
    }

    #[OA\Get(
        path: "/api/aparelhos",
        summary: "List all aparatos",
        description: "Returns a list of all aparatos",
        security: [["sanctum" => []]],
        tags: ["Aparelho"],
        responses: [
            new OA\Response(
                response: 200,
                description: "Successful response",
                content: new OA\JsonContent(
                    type: "array",
                    items: new OA\Items(
                        ref: "#/components/schemas/Aparelho",
                        type: "object"
                    )
                )
             ),
            new OA\Response(
                response: 401,
                description: "Unauthorized"
            )
        ]
    )]
    public function index()
    {
        return $this->AparelhoService->index();
    }

    #[OA\Post(
        path: "/api/aparelhos",
        summary: "Create a new aparelho",
        description: "Creates a new aparelho with the provided data",
        security: [["sanctum" => []]],
        tags: ["Aparelho"],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                type: "object",
                required: ["name", "power", "voltage", "marca", "setor_id"],
                properties: [
                    new OA\Property(property: "name", type: "string", example: "TV"),
                    new OA\Property(property: "power", type: "number", format: "float", example: 150.00),
                    new OA\Property(property: "voltage", type: "number", format: "float", example: 220.00),
                    new OA\Property(property: "marca", type: "string", example: "Samsung"),
                    new OA\Property(property: "setor_id", type: "integer", example: 1)
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 201,
                description: "Aparelho created successfully",
                content: new OA\JsonContent(
                    ref: "#/components/schemas/Aparelho",
                    type: "object"
                )
             ),
            new OA\Response(
                response: 400,
                description: "Bad request"
            ),
            new OA\Response(
                response: 401,
                description: "Unauthorized"
            )
        ]
    )]
    public function store(Request $request)
    {
        $data = $request->validate([
            'name' => 'required|string',
            'power' => 'required|decimal:2',
            'voltage' => 'required|decimal:2',
            'marca' => 'required|string',
            'setor_id' => 'required|integer'
        ]);

        return $this->AparelhoService->createAparelho($data);
    }

    #[OA\Put(
        path: "/api/aparelhos/{id}",
        summary: "Update an existing aparelho",
        description: "Updates an existing aparelho with the provided data",
        security: [["sanctum" => []]],
        tags: ["Aparelho"],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "name", type: "string", example: "TV"),
                    new OA\Property(property: "power", type: "number", format: "float", example: 150.00),
                    new OA\Property(property: "voltage", type: "number", format: "float", example: 220.00),
                    new OA\Property(property: "marca", type: "string", example: "Samsung"),
                    new OA\Property(property: "setor_id", type: "integer", example: 1)
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: "Aparelho updated successfully",
                content: new OA\JsonContent(
                    ref: "#/components/schemas/Aparelho",
                    type: "object"
                )
             ),
            new OA\Response(
                response: 400,
                description: "Bad request"
            ),
            new OA\Response(
                response: 401,
                description: "Unauthorized"
            )
        ]
    )]
    public function update(Request $request, int $id)
    {
        $data = $request->validate([
            'name' => 'sometimes|required|string',
            'power' => 'sometimes|required|decimal:2',
            'voltage' => 'sometimes|required|decimal:2',
            'marca' => 'sometimes|required|string',
            'setor_id' => 'sometimes|required|integer'
        ]);

        return $this->AparelhoService->editAparelho($data, $id);
    }

    #[OA\Delete(
        path: "/api/aparelhos/{id}",
        summary: "Delete an existing aparelho",
        description: "Deletes an existing aparelho with the provided ID",
        security: [["sanctum" => []]],
        tags: ["Aparelho"],
        responses: [
            new OA\Response(
                response: 200,
                description: "Aparelho deleted successfully"
            ),
            new OA\Response(
                response: 400,
                description: "Bad request"
            ),
            new OA\Response(
                response: 401,
                description: "Unauthorized"
            )
        ]
    )]
    public function delete(int $id)
    {
        return $this->AparelhoService->deleteAparelho($id);
    }
}
