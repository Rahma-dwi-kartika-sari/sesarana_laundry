<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Service extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'description',
        'estimated_duration_hours',
        'price_per_kg',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'estimated_duration_hours' => 'integer',
            'price_per_kg' => 'float',
            'is_active' => 'boolean',
        ];
    }

    public function orders(): HasMany
    {
        return $this->hasMany(Order::class);
    }
}
