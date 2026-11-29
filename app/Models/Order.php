<?php

namespace App\Models;

use App\Enums\OrderStatus;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Order extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'service_id',
        'created_by',
        'customer_name',
        'customer_phone',
        'weight_kg',
        'unit_price',
        'total_price',
        'estimated_duration_hours',
        'estimated_completion_at',
        'current_status',
        'picked_up_at',
    ];

    protected function casts(): array
    {
        return [
            'weight_kg' => 'float',
            'unit_price' => 'float',
            'total_price' => 'float',
            'estimated_duration_hours' => 'integer',
            'estimated_completion_at' => 'datetime',
            'picked_up_at' => 'datetime',
            'current_status' => OrderStatus::class,
        ];
    }

    public function customer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function service(): BelongsTo
    {
        return $this->belongsTo(Service::class);
    }

    public function histories(): HasMany
    {
        return $this->hasMany(OrderStatusHistory::class)->orderBy('changed_at');
    }
}
