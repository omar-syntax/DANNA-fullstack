<?php

namespace Database\Factories;

use App\Models\Newborn;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Newborn>
 */
class NewbornFactory extends Factory
{
    protected $model = Newborn::class;

    public function definition(): array
    {
        return [
            'full_name' => fake()->name(),
            'date_of_birth' => fake()->dateTimeBetween('-2 years', 'today')->format('Y-m-d'),
            'gender' => fake()->randomElement(['female', 'male']),
            'medical_notes' => null,
            'required_care_details' => null,
            'current_location' => null,
        ];
    }
}
