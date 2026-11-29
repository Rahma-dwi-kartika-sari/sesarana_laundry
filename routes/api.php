<?php

use App\Http\Controllers\Api\V1\Admin\CustomerController;
use App\Http\Controllers\Api\V1\Admin\OrderController as AdminOrderController;
use App\Http\Controllers\Api\V1\Admin\ServiceController as AdminServiceController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\CustomerOrderController;
use App\Http\Controllers\Api\V1\ServiceController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:10,1');
    Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:5,1');
    Route::get('/services', [ServiceController::class, 'index']);

    Route::middleware(['auth:sanctum', 'throttle:60,1'])->group(function () {
        Route::post('/logout', [AuthController::class, 'logout']);

        Route::get('/orders/me', [CustomerOrderController::class, 'index']);
        Route::get('/orders/{order}', [CustomerOrderController::class, 'show'])
            ->can('view', 'order');

        Route::prefix('admin')->middleware('can:viewAnyAdmin,App\Models\Order')->group(function () {
            Route::get('/customers', [CustomerController::class, 'index']);
            Route::post('/orders', [AdminOrderController::class, 'store']);
            Route::get('/orders', [AdminOrderController::class, 'index']);
            Route::get('/orders/{order}', [AdminOrderController::class, 'show']);
            Route::patch('/orders/{order}/status', [AdminOrderController::class, 'updateStatus']);
            Route::patch('/orders/{order}/pickup', [AdminOrderController::class, 'pickup']);
            Route::post('/services', [AdminServiceController::class, 'store']);
            Route::patch('/services/{service}', [AdminServiceController::class, 'update']);
        });
    });
});
