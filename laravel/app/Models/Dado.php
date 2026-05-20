<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use OpenApi\Attributes as OA;

#[OA\Schema(
    schema: "Dado",
    type: "object",
    properties: [
        new OA\Property(property: "id", type: "integer", example: 1),
        new OA\Property(property: "terminal_id", type: "integer", example: 1),
        new OA\Property(property: "aparelho_id", type: "integer", example: 1),
        new OA\Property(property: "data", type: "string", format: "date-time", example: "2024-05-13T14:35:15Z"),
        new OA\Property(property: "power", type: "number", format: "float", example: 150.000),
        new OA\Property(property: "voltage", type: "number", format: "float", example: 220.000),
        new OA\Property(property: "current", type: "number", format: "float", example: 0.682),
        new OA\Property(property: "energy", type: "number", format: "float", example: 30.000),
        new OA\Property(property: "frequency", type: "number", format: "float", example: 60.000),
        new OA\Property(property: "pf", type: "number", format: "float", example: 0.95),
    ]
)]
#[Fillable(['terminal_id', 'aparelho_id', 'data', 'power', 'voltage', 'current', 'energy', 'frequency', 'pf'])]
class Dado extends Model
{
    protected function casts(): array
    {
        return [
            'data' => 'datetime',
            'power' => 'decimal:3',
            'voltage' => 'decimal:3',
            'current' => 'decimal:3',
            'energy' => 'decimal:3',
            'frequency' => 'decimal:3',
            'pf' => 'decimal:3',
        ];
    }
}
