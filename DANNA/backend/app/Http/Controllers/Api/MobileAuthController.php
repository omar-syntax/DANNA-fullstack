<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password as PasswordRule;
use Illuminate\Validation\ValidationException;
use Laravel\Sanctum\PersonalAccessToken;

class MobileAuthController extends Controller
{
    public function register(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'string', 'email', 'max:255', 'unique:users,email'],
            'phone' => ['required', 'string', 'max:32'],
            'password' => ['required', 'string', PasswordRule::min(12), 'confirmed'],
            'password_confirmation' => ['required', 'string'],
            'preferred_language' => ['required', 'string', 'in:ar,en'],
            'privacy_accepted' => ['accepted'],
        ]);

        $user = User::query()->create([
            'name' => trim($validated['name']),
            'email' => mb_strtolower(trim($validated['email'])),
            'phone' => trim($validated['phone']),
            'password' => $validated['password'],
            'preferred_language' => $validated['preferred_language'],
        ]);

        $user->forceFill([
            'role' => 'patient',
            'status' => 'active',
            'privacy_accepted_at' => now(),
            'last_login_at' => now(),
        ])->save();

        $user->patientProfile()->create();

        $token = $user->createToken('mobile', ['mobile'])->plainTextToken;

        return response()->json([
            'data' => [
                'token' => $token,
                'user' => $this->publicUser($user),
            ],
        ], 201);
    }

    public function login(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => ['required', 'string', 'email', 'max:255'],
            'password' => ['required', 'string'],
        ]);

        $user = User::query()
            ->where('email', mb_strtolower(trim($validated['email'])))
            ->where('role', 'patient')
            ->first();

        if (! $user || $user->status !== 'active' || ! Hash::check($validated['password'], $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['The provided credentials do not match our records.'],
            ]);
        }

        $user->forceFill(['last_login_at' => now()])->save();
        $token = $user->createToken('mobile', ['mobile'])->plainTextToken;

        return response()->json([
            'data' => [
                'token' => $token,
                'user' => $this->publicUser($user),
            ],
        ]);
    }

    public function user(Request $request): JsonResponse
    {
        return response()->json(['data' => $this->publicUser($request->user())]);
    }

    public function updateProfile(Request $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:255'],
            'phone' => ['sometimes', 'required', 'string', 'max:32'],
            'preferred_language' => ['sometimes', 'required', 'string', 'in:ar,en'],
        ]);

        $user->fill(array_intersect_key($validated, array_flip([
            'name',
            'phone',
            'preferred_language',
        ])))->save();

        return response()->json(['data' => $this->publicUser($user->refresh())]);
    }

    public function changePassword(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'current_password' => ['required', 'string'],
            'password' => ['required', 'string', PasswordRule::min(12), 'confirmed', 'different:current_password'],
            'password_confirmation' => ['required', 'string'],
        ]);

        if (! Hash::check($validated['current_password'], $request->user()->password)) {
            throw ValidationException::withMessages([
                'current_password' => ['The current password is incorrect.'],
            ]);
        }

        $request->user()->forceFill(['password' => $validated['password']])->save();

        return response()->json(['message' => 'Your password has been changed.']);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()?->delete();
        if ($request->bearerToken()) {
            PersonalAccessToken::findToken($request->bearerToken())?->delete();
        }

        return response()->json(['message' => 'You have been signed out.']);
    }

    private function publicUser(User $user): array
    {
        $user->loadMissing(['patientProfile', 'newborns']);

        return [
            ...$user->only([
                'id',
                'name',
                'email',
                'phone',
                'role',
                'status',
                'preferred_language',
                'last_login_at',
            ]),
            'notification_preferences' => $user->notification_preferences ?? [],
            'patient_profile' => $user->patientProfile,
            'newborns' => $user->newborns->values(),
        ];
    }
}
