<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use OpenApi\Attributes as OA;

#[OA\Schema(
    schema: "Aparelho",
    type: "object",
    properties: [
        new OA\Property(property: "id", type: "integer", example: 1),
        new OA\Property(property: "name", type: "string", example: "TV"),
        new OA\Property(property: "power", type: "number", format: "float", example: 150.00),
        new OA\Property(property: "voltage", type: "number", format: "float", example: 220.00),
        new OA\Property(property: "marca", type: "string", example: "Samsung"),
        new OA\Property(property: "setor_id", type: "integer", example: 1)
    ]
)]
#[Fillable(['name', 'power', 'voltage', 'marca', 'setor_id', 'user_id'])]
class Aparelho extends Model
{
    public function setor()
    {
        return $this->belongsTo(Setor::class, 'setor_id');
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function terminals()
    {
        return $this->hasMany(Terminal::class, 'aparelho_id');
    }

    protected function casts(): array
    {
        return [
            'power' => 'float',
            'voltage' => 'float',
        ];
    }
}
