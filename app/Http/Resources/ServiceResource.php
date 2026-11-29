<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ServiceResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'description' => $this->description,
            'estimated_duration_hours' => $this->estimated_duration_hours,
            'price_per_kg' => $this->price_per_kg,
            'is_active' => $this->is_active,
        ];
    }
}
