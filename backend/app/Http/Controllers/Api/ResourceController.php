<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Resource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ResourceController extends Controller
{
    public function index(): JsonResponse
    {
        $resources = Resource::query()
            ->orderBy('name')
            ->get(['id', 'name']);

        return response()->json($resources);
    }
}
