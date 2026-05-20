<?php

namespace App\OpenApi;

use OpenApi\Attributes as OA;

#[OA\Info(
    version: "1.2.0",
    title: "Pulse Energy API"
)]

#[OA\SecurityScheme(
    securityScheme: "sanctum",
    description: "Cole apenas o token retornado em access_token. O Swagger adiciona o prefixo Bearer automaticamente.",
    type: "http",
    scheme: "bearer",
    bearerFormat: "Sanctum"
)]

class OpenApiSpec
{
}
