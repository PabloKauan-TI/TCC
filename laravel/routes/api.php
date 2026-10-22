<?php

use App\Http\Controllers\AparelhoController;
use App\Http\Controllers\DadoController;
use App\Http\Controllers\SetorController;
use App\Http\Controllers\TerminalController;
use App\Http\Controllers\UserController;
use Illuminate\Support\Facades\Route;

Route::post('/login', [UserController::class, 'login']);
Route::post('/users', [UserController::class, 'store']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/users', [UserController::class, 'index']);
    Route::put('/users', [UserController::class, 'update']);
    Route::get('/users/logout', [UserController::class, 'logout']);

    Route::get('/setores', [SetorController::class, 'index']);
    Route::post('/setores', [SetorController::class, 'store']);
    Route::put('/setores/{id}', [SetorController::class, 'update']);
    Route::delete('/setores/{id}', [SetorController::class, 'destroy']);

    Route::get('/aparelhos', [AparelhoController::class, 'index']);
    Route::post('/aparelhos', [AparelhoController::class, 'store']);
    Route::put('/aparelhos/{id}', [AparelhoController::class, 'update']);
    Route::delete('/aparelhos/{id}', [AparelhoController::class, 'delete']);

    Route::get('/terminals', [TerminalController::class, 'index']);
    Route::post('/terminals', [TerminalController::class, 'store']);
    Route::put('/terminals/{id}', [TerminalController::class, 'update']);
    Route::delete('/terminals/{id}', [TerminalController::class, 'destroy']);
    Route::get('/terminals/{id}', [TerminalController::class, 'show']);
    Route::get('/terminals/{id}/dados', [TerminalController::class, 'getDados']);

    Route::get('/dado/consumo-setor', [DadoController::class, 'getConsumoDoSetor']);
    Route::get('/dado/dataset', [DadoController::class, 'baixarDataset']);
});
