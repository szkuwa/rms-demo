<?php

use App\Http\Controllers\Api\BookingController;
use App\Http\Controllers\Api\ResourceController;
use Illuminate\Support\Facades\Route;

Route::post('/bookings', [BookingController::class, 'store']);
Route::get('/resources', [ResourceController::class, 'index']);
