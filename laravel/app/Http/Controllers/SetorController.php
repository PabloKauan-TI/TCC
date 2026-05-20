<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Services\SetorService;
use OpenApi\Attributes as OA;

class SetorController extends Controller
{
    private SetorService $setorService;

    public function __construct(SetorService $setorService)
    {
        $this->setorService = $setorService;
    }

    #[OA\Get(
        path: "/api/setores",
        summary: "Get all setores",
        description: "Retrieve a list of all setores for the authenticated user",
        security: [["sanctum" => []]],
        tags: ["Setor"],
        responses: [
            new OA\Response(
                response: 200,
                description: "Successful response",
                content: new OA\JsonContent(
                    type: "array",
                    items: new OA\Items(
                        ref: "#/components/schemas/Setor",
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
        return $this->setorService->index();
    }

    #[OA\Post(
        path: "/api/setores",
        summary: "Create a new setor",
        description: "Create a new setor for the authenticated user",
        security: [["sanctum" => []]],
        tags: ["Setor"],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                type: "object",
                required: ["name"],
                properties: [
                    new OA\Property(
                        property: "name",
                        type: "string",
                        description: "The name of the setor"
                    )
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 201,
                description: "Setor created successfully",
                content: new OA\JsonContent(
                    type: "object",
                    ref: "#/components/schemas/Setor"
                )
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
                description: "Unauthorized"
            )
        ]
    )]
    public function store(Request $request)
    {
        $data = $request->validate([
            'name' => 'required|string|max:255',
        ]);

        return $this->setorService->createSetor($data);
    }


    #[OA\Put(
        path: "/api/setores/{id}",
        summary: "Update setor information",
        description: "Update the information of an existing setor",
        security: [["sanctum" => []]],
        tags: ["Setor"],
        parameters: [
            new OA\Parameter(
                name: "id",
                in: "path",
                description: "The ID of the setor to update",
                required: true,
                schema: new OA\Schema(type: "integer")
            )
        ],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(
                        property: "nome",
                        type: "string",
                        description: "The name of the setor"
                    )
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: "Setor updated successfully",
                content: new OA\JsonContent(
                    type: "object",
                    ref: "#/components/schemas/Setor"
                )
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
                description: "Unauthorized"
            )
        ]
    )]
    public function update(Request $request, int $id)
    {
        $data = $request->validate([
            'name' => 'required|string|max:255',
        ]);

        return $this->setorService->editSetor($data, $id);
    }

    #[OA\Delete(
        path: "/api/setores/{id}",
        summary: "Delete a setor",
        description: "Delete an existing setor",
        security: [["sanctum" => []]],
        tags: ["Setor"],
        parameters: [
            new OA\Parameter(
                name: "id",
                in: "path",
                description: "The ID of the setor to delete",
                required: true,
                schema: new OA\Schema(type: "integer")
            )
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: "Setor deleted successfully"
            ),
            new OA\Response(
                response: 400,
                description: "Cannot delete setor with associated aparelhos"
            ),
            new OA\Response(
                response: 401,
                description: "Unauthorized"
            )
        ]
    )]
    public function destroy(int $id)
    {
        return $this->setorService->deleteSetor($id);
    }
}
