<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureArticleManager
{
    public function handle(Request $request, Closure $next): Response
    {
        if (! in_array($request->user()?->role, ['super_admin', 'hospital_admin'], true)) {
            return response()->json(['message' => 'This action is not authorized.'], 403);
        }

        return $next($request);
    }
}
