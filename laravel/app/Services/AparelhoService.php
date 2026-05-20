<?php

namespace App\Services;

use App\Models\Aparelho;
use Illuminate\Support\Facades\Auth;

class AparelhoService
{
    public function index()
    {
        $user = Auth::user();
        return Aparelho::where('user_id', $user->id)->get();
    }

    public function createAparelho(array $data)
    {
        $user = Auth::user();
        $data['user_id'] = $user->id;
        return Aparelho::create($data);
    }

    public function editAparelho(array $data, int $id)
    {
        $aparelho = Aparelho::find($id);    
    
        $aparelho->update($data);
        return $aparelho;
    }

    public function deleteAparelho(int $id)
    {
        $aparelho = Aparelho::find($id);
        $aparelho->delete();
        return response()->json(['message' => 'Aparelho deleted successfully']);
    }
}