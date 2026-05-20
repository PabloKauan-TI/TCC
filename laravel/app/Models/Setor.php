<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use OpenApi\Attributes as OA;

#[OA\Schema(
    title: 'Setor',
    description: 'Modelo de setor',
    required: ['name'],
    properties: [
        new OA\Property(property: 'id', type: 'integer', readOnly: true),
        new OA\Property(property: 'name', type: 'string', maxLength: 255),
    ]
)]
#[Fillable(['name', 'id_user'])]
#[Hidden(['id_user', 'created_at', 'updated_at'])]
class Setor extends Model
{
    //
}
