<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BahanController;
use App\Http\Controllers\Api\StokController;
use App\Http\Controllers\Api\LaporanController;
use App\Http\Controllers\Api\HistoryController;
use App\Http\Controllers\Api\UserController;
use App\Http\Controllers\Api\LicenseController;
use App\Http\Controllers\Api\TokoController;
use App\Http\Controllers\Api\TransferBahanController;
use Illuminate\Support\Facades\Route;

// Authentication
Route::post('/login', [AuthController::class, 'login']);
Route::post('/register', [AuthController::class, 'register']);

// Bahan Management
Route::get('/bahan', [BahanController::class, 'index']);
Route::post('/bahan', [BahanController::class, 'store']);
Route::put('/bahan/{id}', [BahanController::class, 'update']);
Route::delete('/bahan/{id}', [BahanController::class, 'destroy']);

// Stok Transactions
Route::post('/stok/in', [StokController::class, 'stokIn']);
Route::post('/stok/out', [StokController::class, 'stokOut']);

// Transfer Bahan antar Cabang
Route::post('/transfer-bahan', [TransferBahanController::class, 'transferBahan']);

// Laporan
Route::get('/laporan', [LaporanController::class, 'index']);

// History
Route::get('/history', [HistoryController::class, 'index']);
Route::delete('/history/{id}', [HistoryController::class, 'destroy']);

// User Management
Route::get('/users', [UserController::class, 'index']);
Route::post('/users', [UserController::class, 'store']);
Route::put('/users/{id}', [UserController::class, 'update']);
Route::delete('/users/{id}', [UserController::class, 'destroy']);
Route::get('/me', [UserController::class, 'me']);

// License (JWT-based License System)
Route::get('/license/jwks.json', [LicenseController::class, 'jwks']);
Route::post('/license/activate', [LicenseController::class, 'activate']);
Route::post('/license/refresh', [LicenseController::class, 'refresh']);
Route::post('/license/deactivate', [LicenseController::class, 'deactivate']);
Route::post('/license/trial', [LicenseController::class, 'trial']);

// Toko
Route::get('/toko', [TokoController::class, 'index']); // Get all toko by owner_id
Route::post('/toko', [TokoController::class, 'store']); // Create new cabang
Route::get('/toko/{id}', [TokoController::class, 'show']);
Route::put('/toko/{id}', [TokoController::class, 'update']);
Route::delete('/toko/{id}', [TokoController::class, 'destroy']); // Delete cabang
