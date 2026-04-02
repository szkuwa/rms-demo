<?php

namespace App\Services;

use App\Models\Booking;
use App\Models\Resource;
use Illuminate\Support\Facades\DB;

final class BookingService
{
    public function create(array $data): Booking
    {
        return DB::transaction(function () use ($data) {
            $resource = Resource::query()
                ->whereKey($data['resource_id'])
                ->lockForUpdate()
                ->firstOrFail();

            $hasOverlap = Booking::query()
                ->where('resource_id', $resource->id)
                ->where('start_at', '<', $data['end_at'])
                ->where('end_at', '>', $data['start_at'])
                ->exists();

            if ($hasOverlap) {
                throw new \Exception('Resource is not available');
            }

            return Booking::query()->create([
                'resource_id' => $resource->id,
                'start_at' => $data['start_at'],
                'end_at' => $data['end_at'],
                'customer_name' => $data['customer_name'],
            ]);
        });
    }
}
