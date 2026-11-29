<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class RegisterRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:100'],
            'phone' => ['required', 'string', 'max:15', 'unique:users,phone'],
            'address' => ['nullable', 'string'],
            'gender' => ['nullable', 'in:L,P'],
            'password' => ['required', 'string', 'min:6', 'confirmed'],
        ];
    }
}
