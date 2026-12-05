<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsurePatientUser
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if (! $user || $user->role !== 'patient' || $user->status !== 'active') {
            return response()->json(['message' => 'This action is not authorized.'], 403);
        }

        return $next($request);
    }
}
