<?php

namespace App\Services;

use App\Models\Aparelho;
use App\Models\Setor;
use Illuminate\Support\Facades\Auth;

class SetorService
{
    public function index()
    {
        $user = Auth::user();
        return Setor::where('id_user', $user->id)->get();
    }    

    public function createSetor(array $data)
    {
        $user = Auth::user();
        $data['id_user'] = $user->id;

        return Setor::create($data);
    }

    public function getSetorById(int $id)
    {
        return Setor::find($id);
    }

    public function getSetoresByUser(int $userId)
    {
        return Setor::where('id_user', $userId)->get();
    }

    public function editSetor(array $data, int $id)
    {
        $setor = Setor::find($id);
        $setor->update($data);
        return $setor;
    }

    public function deleteSetor(int $id)
    {
        $aparelhos = Aparelho::where('setor_id', $id)->count();
        if ($aparelhos > 0) {
            return response()->json(['message' => 'Cannot delete setor with associated aparelhos'], 400);
        }

        $setor = Setor::find($id);
        $setor->delete();
        return response()->json(['message' => 'Setor deleted successfully']);
    }
}