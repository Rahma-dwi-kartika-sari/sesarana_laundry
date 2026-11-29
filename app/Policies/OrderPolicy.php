<?php

namespace App\Policies;

use App\Models\Order;
use App\Models\User;
use Illuminate\Auth\Access\Response;

class OrderPolicy
{
    public function viewAnyAdmin(User $user): bool
    {
        return $user->role === 'admin';
    }

    public function create(User $user): bool
    {
        return $user->role === 'admin';
    }

    public function view(User $user, Order $order): Response
    {
        if ($user->role === 'admin') {
            return Response::allow();
        }

        if ($order->user_id !== null && $order->user_id === $user->id) {
            return Response::allow();
        }

        return Response::denyAsNotFound('Data tidak ditemukan');
    }

    public function updateStatus(User $user, Order $order): bool
    {
        return $user->role === 'admin';
    }
}
