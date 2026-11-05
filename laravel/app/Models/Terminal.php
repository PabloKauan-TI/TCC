<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use OpenApi\Attributes as OA;


#[OA\Schema(
    schema: "Terminal",
    type: "object",
    properties: [
        new OA\Property(property: "id", type: "integer", example: 1),
        new OA\Property(property: "name", type: "string", example: "Terminal 1"),
        new OA\Property(property: "mac", type: "string", example: "00:1B:44:11:3A:B7"),
        new OA\Property(property: "ssid", type: "string", example: "MyWiFiNetwork"),
        new OA\Property(property: "password", type: "string", example: "password123"),
        new OA\Property(property: "aparelho_id", type: "integer", example: 1),
        new OA\Property(property: "setor_id", type: "integer", example: 1),
    ]
)]
#[Fillable(['name', 'mac', 'ssid', 'password', 'aparelho_id', 'setor_id', 'user_id'])]
class Terminal extends Model
{
    public function aparelho()
    {
        return $this->belongsTo(Aparelho::class, 'aparelho_id');
    }

    public function setor()
    {
        return $this->belongsTo(Setor::class, 'setor_id');
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    protected function casts(): array
    {
        return [
            'mac' => 'string',
            'ssid' => 'string',
            'password' => 'string',
        ];
    }
}
