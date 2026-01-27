<?php

namespace App\Http\Controllers\Api;

use App\Models\License;
use App\Models\LicenseActivation;
use App\Models\TrialLicense;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;

class LicenseController extends Controller
{
    /**
     * Get JWT public keys in JWKS format
     * 
     * @return \Illuminate\Http\JsonResponse
     */
    public function jwks()
    {
        try {
            $publicKeyPath = storage_path('keys/public.pem');
            
            if (!file_exists($publicKeyPath)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Public key not found',
                    'error' => 'key_not_found'
                ], 500);
            }

            $publicKey = file_get_contents($publicKeyPath);
            $res = openssl_pkey_get_details(openssl_pkey_get_public($publicKey));
            
            return response()->json([
                'keys' => [
                    [
                        'kty' => 'RSA',
                        'use' => 'sig',
                        'kid' => 'stock-opname-2024',
                        'alg' => 'RS256',
                        'n' => rtrim(strtr(base64_encode($res['rsa']['n']), '+/', '-_'), '='),
                        'e' => rtrim(strtr(base64_encode($res['rsa']['e']), '+/', '-_'), '='),
                    ]
                ]
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to generate JWKS',
                'error' => 'jwks_generation_failed'
            ], 500);
        }
    }

    /**
     * Activate license key and bind to device
     * 
     * @param Request $request
     * @return \Illuminate\Http\JsonResponse
     */
    public function activate(Request $request)
    {
        $validated = $request->validate([
            'licenseKey' => 'required|string',
            'deviceId' => 'required|string',
            'accountId' => 'nullable|string',
        ]);

        // 1. Find license
        $license = License::where('license_key', $validated['licenseKey'])->first();
        
        if (!$license) {
            return response()->json([
                'success' => false,
                'message' => 'License key not found',
                'error' => 'not_found'
            ], 404);
        }

        // 2. Check status
        if ($license->status !== 'active') {
            return response()->json([
                'success' => false,
                'message' => 'License is not active',
                'error' => 'inactive'
            ], 403);
        }

        // 3. Check expiry
        if ($license->expires_at && now()->isAfter($license->expires_at)) {
            $license->update(['status' => 'expired']);
            return response()->json([
                'success' => false,
                'message' => 'License has expired',
                'error' => 'expired'
            ], 403);
        }

        // 4. Check if already bound to another device
        if ($license->bound_device_id && $license->bound_device_id !== $validated['deviceId']) {
            return response()->json([
                'success' => false,
                'message' => 'License is already bound to another device',
                'error' => 'license_bound'
            ], 403);
        }

        // 5. Check max devices
        $activeDevices = LicenseActivation::where('license_id', $license->id)
            ->whereNull('deactivated_at')
            ->count();
        
        if ($activeDevices >= $license->max_devices) {
            return response()->json([
                'success' => false,
                'message' => 'Maximum device limit reached',
                'error' => 'max_devices_reached'
            ], 403);
        }

        // 6. Generate JWT
        $payload = [
            'iss' => 'stock-opname-license-server',
            'sub' => $license->license_key,
            'iat' => time(),
            'exp' => $license->expires_at ? $license->expires_at->timestamp : strtotime('+1 year'),
            'plan' => $license->plan,
            'type' => 'license',
            'licenseKey' => $license->license_key,
            'deviceId' => $validated['deviceId'],
            'expiresAt' => $license->expires_at ? $license->expires_at->toIso8601String() : null,
        ];

        try {
            $privateKey = file_get_contents(storage_path('keys/private.pem'));
            $jwt = JWT::encode($payload, $privateKey, 'RS256');
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to generate JWT token',
                'error' => 'jwt_generation_failed'
            ], 500);
        }

        // 7. Bind device
        if (!$license->bound_device_id) {
            $license->update([
                'bound_device_id' => $validated['deviceId'],
                'bound_at' => now(),
            ]);
        }

        // 8. Record activation
        LicenseActivation::create([
            'license_id' => $license->id,
            'user_id' => $validated['accountId'] ?? null,
            'device_id' => $validated['deviceId'],
            'jwt_token' => $jwt,
            'ip_address' => $request->ip(),
            'user_agent' => $request->userAgent(),
        ]);

        // 9. Update user license_token and license_key
        if (isset($validated['accountId']) && $validated['accountId']) {
            $user = \App\Models\User::find($validated['accountId']);
            if ($user) {
                $user->license_token = $jwt;
                $user->license_key = $license->license_key;
                $user->is_trial = false;
                $user->trial_expires_at = null;
                $user->save();

                // 10. If owner, update toko license_token
                if ($user->role === 'owner' && $user->toko_id) {
                    \App\Models\Toko::where('id', $user->toko_id)
                        ->update([
                            'license_token' => $jwt,
                        ]);
                }
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'License activated successfully',
            'token' => $jwt,
        ]);
    }

    /**
     * Refresh JWT token
     * 
     * @param Request $request
     * @return \Illuminate\Http\JsonResponse
     */
    public function refresh(Request $request)
    {
        $token = $request->bearerToken();
        
        if (!$token) {
            return response()->json([
                'success' => false,
                'message' => 'No token provided',
                'error' => 'no_token'
            ], 401);
        }

        try {
            // Decode existing token
            $publicKey = file_get_contents(storage_path('keys/public.pem'));
            $decoded = JWT::decode($token, new Key($publicKey, 'RS256'));

            // Check if license is still valid
            if ($decoded->type === 'license') {
                $license = License::where('license_key', $decoded->licenseKey)->first();
                
                if (!$license || $license->status !== 'active') {
                    return response()->json([
                        'success' => false,
                        'message' => 'License is no longer valid',
                        'error' => 'invalid_license'
                    ], 403);
                }
            }

            // Generate new token with extended expiry
            $payload = (array) $decoded;
            $payload['iat'] = time();
            $payload['exp'] = strtotime('+30 days');

            $privateKey = file_get_contents(storage_path('keys/private.pem'));
            $newJwt = JWT::encode($payload, $privateKey, 'RS256');

            return response()->json([
                'success' => true,
                'message' => 'Token refreshed successfully',
                'token' => $newJwt,
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid or expired token',
                'error' => 'invalid_token'
            ], 401);
        }
    }

    /**
     * Deactivate license from device
     * 
     * @param Request $request
     * @return \Illuminate\Http\JsonResponse
     */
    public function deactivate(Request $request)
    {
        $token = $request->bearerToken();
        
        if (!$token) {
            return response()->json([
                'success' => false,
                'message' => 'No token provided',
                'error' => 'no_token'
            ], 401);
        }

        try {
            // Decode token
            $publicKey = file_get_contents(storage_path('keys/public.pem'));
            $decoded = JWT::decode($token, new Key($publicKey, 'RS256'));

            // Find and deactivate
            if ($decoded->type === 'license') {
                $activation = LicenseActivation::where('device_id', $decoded->deviceId)
                    ->whereNull('deactivated_at')
                    ->first();
                
                if ($activation) {
                    $activation->update(['deactivated_at' => now()]);
                }

                // Unbind device if this is the bound device
                $license = License::where('license_key', $decoded->licenseKey)->first();
                if ($license && $license->bound_device_id === $decoded->deviceId) {
                    $license->update(['bound_device_id' => null, 'bound_at' => null]);
                }
            } elseif ($decoded->type === 'trial') {
                // Deactivate trial
                $trial = TrialLicense::where('device_id', $decoded->deviceId)->first();
                if ($trial) {
                    $trial->update(['is_active' => false]);
                }
            }

            return response()->json([
                'success' => true,
                'message' => 'License deactivated successfully',
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to deactivate license',
                'error' => 'deactivation_failed'
            ], 400);
        }
    }

    /**
     * Start trial period
     * 
     * @param Request $request
     * @return \Illuminate\Http\JsonResponse
     */
    public function trial(Request $request)
    {
        $validated = $request->validate([
            'deviceId' => 'required|string',
            'durationDays' => 'nullable|integer|min:1|max:30',
        ]);

        $durationDays = $validated['durationDays'] ?? 2;

        // Check if device already has trial
        $existingTrial = TrialLicense::where('device_id', $validated['deviceId'])->first();
        
        if ($existingTrial) {
            return response()->json([
                'success' => false,
                'message' => 'Trial already exists for this device',
                'error' => 'trial_exists'
            ], 403);
        }

        // Create trial
        $expiresAt = now()->addDays($durationDays);
        
        $payload = [
            'iss' => 'stock-opname-license-server',
            'sub' => 'trial-' . $validated['deviceId'],
            'iat' => time(),
            'exp' => $expiresAt->timestamp,
            'plan' => 'trial',
            'type' => 'trial',
            'deviceId' => $validated['deviceId'],
            'durationDays' => $durationDays,
            'expiresAt' => $expiresAt->toIso8601String(),
        ];

        try {
            $privateKey = file_get_contents(storage_path('keys/private.pem'));
            $jwt = JWT::encode($payload, $privateKey, 'RS256');
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to generate trial token',
                'error' => 'jwt_generation_failed'
            ], 500);
        }

        // Save trial
        TrialLicense::create([
            'device_id' => $validated['deviceId'],
            'duration_days' => $durationDays,
            'expires_at' => $expiresAt,
            'jwt_token' => $jwt,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Trial started successfully',
            'token' => $jwt,
            'expiresAt' => $expiresAt->toIso8601String(),
        ]);
    }
}
