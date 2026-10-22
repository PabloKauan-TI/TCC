<?php

namespace App\Http\Controllers;

use App\Services\UserService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use OpenApi\Attributes as OA;

class UserController extends Controller
{
    private UserService $userService;

    public function __construct(UserService $userService)
    {
        $this->userService = $userService;
    }

    #[OA\Get(
        path: "/api/users",
        summary: "Get user information",
        description: "Retrieve the authenticated user's information",
        security: [["sanctum" => []]],
        tags: ["User"],
        responses: [
            new OA\Response(
                response: 200,
                description: "Successful response",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(
                            property: "user",
                            ref: "#/components/schemas/User",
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
    function index()
    {
        $user = Auth::user();

        return response()->json([
            'user' => $user
        ], 200);
    }


    #[OA\Post(
        path: "/api/users",
        summary: "Create a new user",
        description: "Create a new user account",
        security: [["sanctum" => []]],
        tags: ["User"],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "name", type: "string", example: "Test User"),
                    new OA\Property(property: "email", type: "string", format: "email"),
                    new OA\Property(property: "password", type: "string", format: "password"),
                    new OA\Property(property: "taxa", type: "number", format: "float", example: 6.54),
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 201,
                description: "User created successfully",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(
                            property: "user",
                            ref: "#/components/schemas/User",
                            type: "object"
                        )
                    ]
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
            )
        ]
    )]
    function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:8|AlphaNum',
            'taxa' => 'required|decimal:0,2'
        ]);

        $user = $this->userService->createUser($request->only('name', 'email', 'password', 'taxa'));

        return response()->json([
            'user' => $user
        ], 201);
    }

    #[OA\Put(
        path: "/api/users",
        summary: "Update user information",
        description: "Update the authenticated user's information",
        security: [["sanctum" => []]],
        tags: ["User"],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "name", type: "string", example: "Test User"),
                    new OA\Property(property: "email", type: "string", format: "email"),
                    new OA\Property(property: "password", type: "string", format: "password"),
                    new OA\Property(property: "taxa", type: "number", format: "float", example: 6.54),
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: "User updated successfully",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(
                            property: "message",
                            type: "string"
                        ),
                        new OA\Property(
                            property: "user",
                            ref: "#/components/schemas/User",
                            type: "object"
                        )
                    ]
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
            )
        ]
    )]
    function update(Request $request)
    {
        $user = Auth::user();

        $request->validate([
            'name' => 'sometimes|string|max:255',
            'email' => 'sometimes|string|email|max:255|unique:users,email,' . $user->id,
            'password' => 'sometimes|string|min:8|AlphaNum',
            'taxa' => 'sometimes|decimal:0,2'
        ]);

        $user = $this->userService->editUser($user, $request->only('name', 'email', 'password', 'taxa'));

        return response()->json([
            'message' => 'User updated successfully',
            'user' => $user
        ], 200);
    }

    #[OA\Post(
        path: "/api/login",
        summary: "User login",
        description: "Authenticate a user and return an access token",
        tags: ["User"],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                type: "object",
                properties: [
                    new OA\Property(property: "email", type: "string", format: "email"),
                    new OA\Property(property: "password", type: "string", format: "password")
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: "Login successful",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(property: "message", type: "string"),
                        new OA\Property(property: "user", ref: "#/components/schemas/User")
                    ]
                )
            ),
            new OA\Response(
                response: 401,
                description: "Unauthorized"
            )
        ]
    )]
    public function login(Request $request)
    {
        $credentials = $request->validate([
            'email' => 'required|string|email',
            'password' => 'required|string'
        ]);
        if (Auth::attempt($credentials)) {
            /** @var \App\Models\User $user */
            $user = Auth::user();
            // Gera o Token Sanctum para o Frontend autenticar as próximas requisições
            $token = $user->createToken('auth_token')->plainTextToken;
            return response()->json([
                'message' => 'Login realizado com sucesso',
                'token' => $token,
                'user' => $user
            ], 200);
        }
        return response()->json(['error' => 'Unauthorized'], 401);
    }

    #[OA\Get(
        path: "/api/users/logout",
        summary: "User logout",
        description: "Invalidate the user's access token",
        tags: ["User"],
        security: [["sanctum" => []]],
        responses: [
            new OA\Response(
                response: 200,
                description: "Logout successful",
                content: new OA\JsonContent(
                    type: "object",
                    properties: [
                        new OA\Property(property: "message", type: "string")
                    ]
                )
            ),
            new OA\Response(
                response: 401,
                description: "Unauthorized"
            )
        ]
    )]
    public function logout(Request $request)
    {
        /** @var \App\Models\User $user */
        $user = Auth::user();
        /** @var \Laravel\Sanctum\PersonalAccessToken|null $token */
        $token = $user->currentAccessToken();
        if ($token) {
            $token->delete();
        }
        return response()->json([
            'message' => 'Logout realizado com sucesso'
        ], 200);
    }
}
