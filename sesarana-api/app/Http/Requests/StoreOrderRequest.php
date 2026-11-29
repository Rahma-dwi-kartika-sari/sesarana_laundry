<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreOrderRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->role === 'admin';
    }

    public function rules(): array
    {
        return [
            'user_id' => ['nullable', 'integer', Rule::exists('users', 'id')->where('role', 'customer')],
            'service_id' => ['required', 'integer', Rule::exists('services', 'id')->where('is_active', true)],
            'customer_name' => ['required_without:user_id', 'nullable', 'string', 'max:100'],
            'customer_phone' => ['required_without:user_id', 'nullable', 'string', 'max:15'],
            'weight_kg' => ['required', 'numeric', 'min:0.1', 'max:500'],
            'estimated_completion_at' => ['nullable', 'date', 'after:now'],
            'note' => ['nullable', 'string', 'max:500'],
        ];
    }
}
