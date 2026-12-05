<?php

namespace Database\Factories;

use App\Models\Order;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Order>
 */
class OrderFactory extends Factory
{
    protected $model = Order::class;

    public function definition(): array
    {
        return [
            'order_reference' => 'DANNA-ORDER-'.fake()->unique()->bothify('##########'),
            'status' => 'pending',
            'customer_name' => fake()->name(),
            'customer_phone' => '01000000000',
            'delivery_address' => fake()->address(),
            'subtotal' => 0,
            'total' => 0,
            'currency' => 'SAR',
        ];
    }
}
