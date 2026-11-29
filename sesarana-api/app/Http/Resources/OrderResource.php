<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'service_id' => $this->service_id,
            'customer_name' => $this->customer_name,
            'customer_phone' => $this->customer_phone,
            'weight_kg' => $this->weight_kg,
            'unit_price' => $this->unit_price,
            'total_price' => $this->total_price,
            'status' => $this->current_status->value,
            'estimated_duration_hours' => $this->estimated_duration_hours,
            'estimated_completion_at' => $this->estimated_completion_at?->toIso8601String(),
            'picked_up_at' => $this->picked_up_at?->toIso8601String(),
            'created_at' => $this->created_at?->toIso8601String(),
            'service' => new ServiceResource($this->whenLoaded('service')),
            'histories' => OrderHistoryResource::collection($this->whenLoaded('histories')),
        ];
    }
}
