<?php

namespace App\Services;

use App\Models\Terminal;
use Illuminate\Support\Facades\Auth;
use App\Services\RabbitMQService;

class TerminalService
{
    private RabbitMQService $rabbitMQService;

    public function __construct(RabbitMQService $rabbitMQService)
    {
        $this->rabbitMQService = $rabbitMQService;
    }

    public function index()
    {
        $user = Auth::user();
        return Terminal::where('user_id', $user->id)->get();
    }

    public function createTerminal(array $data)
    {
        $user = Auth::user();
        $data['user_id'] = $user->id;
        $terminal = Terminal::create($data);

        $this->rabbitMQService->publish(
            'terminal.{' . $terminal->mac . '}',
            [
                'mac' => $terminal->mac,
                'ssid' => $terminal->ssid,
                'password' => $terminal->password,
                'aparelho' => $terminal->aparelho_id,
            ]
        );

        return $terminal;
    }

    public function getTerminalById(int $id)
    {
        return Terminal::find($id);
    }

    public function getTerminalsBySetor(int $setorId)
    {
        return Terminal::where('setor_id', $setorId)->get();
    }


    public function updateTerminal(array $data, int $id)
    {
        $terminal = Terminal::find($id);
        if (!$terminal) {
            return null;
        }

        $terminal->update($data);

        $this->rabbitMQService->publish(
            'terminal.{' . $terminal->mac . '}',
            [
                'mac' => $terminal->mac,
                'ssid' => $terminal->ssid,
                'password' => $terminal->password,
                'aparelho' => $terminal->aparelho_id,
            ]
        );

        return $terminal;
    }

    public function deleteTerminal(int $id): void
    {
        $terminal = Terminal::find($id);
        if ($terminal) {
            $terminal->delete();
        }
    }
}
