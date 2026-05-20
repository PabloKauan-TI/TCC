<?php

namespace App\Services;

use App\Models\User;

class UserService
{
    public function createUser(array $data)
    {
        return User::create($data);
    }

    public function EditUser(User $user, array $data)
    {
        $user->update($data);
        return $user;
    }
}