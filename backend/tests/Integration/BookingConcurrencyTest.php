<?php

namespace Tests\Integration;

use App\Models\Resource;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

class BookingConcurrencyTest extends TestCase
{
    public function test_only_one_booking_is_created_when_five_clients_try_to_book_same_slot(): void
    {
        $this->assertSame('testing', config('database.connections.mysql.database'));

        $resource = Resource::query()->create([
            'name' => 'Apartment 101',
        ]);

        $payloads = collect(range(1, 5))->map(fn(int $i) => [
            'resource_id' => $resource->id,
            'start_at' => '2026-04-20 14:00:00',
            'end_at' => '2026-04-22 10:00:00',
            'customer_name' => "Customer {$i}",
        ]);

        $baseUrl = rtrim(config('app.url'), '/');

        $responses = Http::pool(fn($pool) => $payloads->map(fn(array $payload) => $pool->as($payload['customer_name'])
            ->post("{$baseUrl}/api/bookings", $payload)
        )->all()
        );

        //$resource->delete();

        $createdCount = collect($responses)
            ->filter(fn($response) => $response->status() === Response::HTTP_CREATED)
            ->count();

        $conflictCount = collect($responses)
            ->filter(fn($response) => $response->status() === Response::HTTP_CONFLICT)
            ->count();

//        $bodies = collect($responses)->map(fn($response) => $response->body())->all();

//        $this->assertEquals($bodies['Customer 1'], '');

        $this->assertSame(1, $createdCount);
        $this->assertSame(4, $conflictCount);

        $this->assertDatabaseCount('bookings', 1);

        $this->assertDatabaseHas('bookings', [
            'resource_id' => $resource->id,
            'start_at' => '2026-04-20 14:00:00',
            'end_at' => '2026-04-22 10:00:00',
        ]);
    }
}
