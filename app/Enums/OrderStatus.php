<?php

namespace App\Enums;

enum OrderStatus: string
{
    case Diterima = 'Diterima';
    case Dicuci = 'Dicuci';
    case Setrika = 'Setrika';
    case Selesai = 'Selesai';
    case Diambil = 'Diambil';

    public function canTransitionTo(self $next): bool
    {
        return match ($this) {
            self::Diterima => $next === self::Dicuci,
            self::Dicuci   => $next === self::Setrika,
            self::Setrika  => $next === self::Selesai,
            self::Selesai  => $next === self::Diambil,
            self::Diambil  => false,
        };
    }
}
