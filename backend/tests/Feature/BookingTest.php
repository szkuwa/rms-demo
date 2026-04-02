<?php

namespace Tests\Feature;

use App\Models\Booking;
use App\Models\Resource;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

class BookingTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        Carbon::setTestNow('2026-04-01 10:00:00');
    }

    protected function tearDown(): void
    {
        parent::tearDown();

        Carbon::setTestNow();
    }


    private function createResource(): Resource
    {
        return Resource::query()->create([
            'name' => 'Apartament 101',
        ]);
    }

    private function createExistingBooking(Resource $resource): Booking
    {
        ['start_at' => $start, 'end_at' => $end] = $this->getDates();

        return Booking::query()->create([
            'resource_id' => $resource->id,
            'start_at' => $start->toDateTimeString(),
            'end_at' => $end->toDateTimeString(),
            'customer_name' => 'Some Customer',
        ]);
    }

    private function getDates(): array
    {
        return [
            'start_at' => \Illuminate\Support\now()->addDays(2),
            'end_at' => now()->addDays(4),
        ];
    }

    public function test_it_rejects_booking_when_start_is_inside_existing_range(): void
    {
        $resource = $this->createResource();
        $this->createExistingBooking($resource);
        ['start_at' => $start, 'end_at' => $end] = $this->getDates();

        $response = $this->postJson('/api/bookings', [
            'resource_id' => $resource->id,
            'start_at' => $start->addHour()->toDateTimeString(),
            'end_at' => $end->addDay()->toDateTimeString(), // end is outside existing range
            'customer_name' => 'John Doe',
        ]);

        $response->assertStatus(Response::HTTP_CONFLICT);
        $this->assertDatabaseCount('bookings', 1);
    }

    public function test_it_rejects_booking_when_end_is_inside_existing_range(): void
    {
        $resource = $this->createResource();
        $this->createExistingBooking($resource);
        ['start_at' => $start, 'end_at' => $end] = $this->getDates();

        $response = $this->postJson('/api/bookings', [
            'resource_id' => $resource->id,
            'start_at' => $start->subDay()->toDateTimeString(), // start is outside existing range
            'end_at' => $end->subHour()->toDateTimeString(),
            'customer_name' => 'John Doe',
        ]);

        $response->assertStatus(Response::HTTP_CONFLICT);
        $this->assertDatabaseCount('bookings', 1);
    }

    public function test_it_rejects_booking_when_new_booking_fully_covers_existing_range(): void
    {
        $resource = $this->createResource();
        $this->createExistingBooking($resource);
        ['start_at' => $start, 'end_at' => $end] = $this->getDates();

        $response = $this->postJson('/api/bookings', [
            'resource_id' => $resource->id,
            'start_at' => $start->subHour()->toDateTimeString(),
            'end_at' => $end->addHour()->toDateTimeString(),
            'customer_name' => 'John Doe',
        ]);

        $response->assertStatus(409);
        $this->assertDatabaseCount('bookings', 1);
    }

    public function test_it_allows_non_overlapping_booking(): void
    {
        $resource = $this->createResource();
        $this->createExistingBooking($resource);
        ['start_at' => $start, 'end_at' => $end] = $this->getDates();

        $response = $this->postJson('/api/bookings', [
            'resource_id' => $resource->id,
            'start_at' => $start->addDays(10)->toDateTimeString(),
            'end_at' => $end->addDays(10)->toDateTimeString(),
            'customer_name' => 'Jane Doe',
        ]);

        $response->assertCreated();
        $this->assertDatabaseCount('bookings', 2);
    }
}
