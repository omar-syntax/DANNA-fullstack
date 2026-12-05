<?php

use App\Models\Product;
use App\Models\ProductCategory;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;

uses(RefreshDatabase::class);

function mobileCatalogUser(): User
{
    $user = User::factory()->create(['email' => 'catalog-patient@example.com']);
    $user->forceFill(['role' => 'patient', 'status' => 'active'])->save();

    return $user->refresh();
}

test('mobile users can browse published products', function () {
    $category = ProductCategory::query()->create(['name' => 'Care']);
    $product = Product::query()->create([
        'name' => 'Care Kit',
        'description' => 'Newborn care kit',
        'price' => 250,
        'product_category_id' => $category->id,
        'stock_quantity' => 5,
        'is_available' => true,
        'is_visible' => true,
    ]);
    Product::query()->create([
        'name' => 'Hidden Kit',
        'product_category_id' => $category->id,
        'stock_quantity' => 5,
        'is_available' => true,
        'is_visible' => false,
    ]);

    $this->getJson('/api/mobile/products?search=care')
        ->assertOk()
        ->assertJsonPath('total', 1)
        ->assertJsonPath('data.0.id', $product->id)
        ->assertJsonPath('data.0.category.name', 'Care');
});

test('mobile users can create and read a real order', function () {
    $user = mobileCatalogUser();
    $category = ProductCategory::query()->create(['name' => 'Feeding']);
    $product = Product::query()->create([
        'name' => 'Bottle',
        'description' => 'Bottle',
        'price' => 100,
        'product_category_id' => $category->id,
        'stock_quantity' => 3,
        'is_available' => true,
        'is_visible' => true,
    ]);
    $token = $user->createToken('mobile', ['mobile'])->plainTextToken;

    $create = $this->withToken($token)
        ->postJson('/api/mobile/orders', [
            'items' => [['product_id' => $product->id, 'quantity' => 2]],
            'customer_name' => 'Parent',
            'customer_phone' => '01000000000',
            'delivery_address' => 'Cairo',
        ])
        ->assertCreated()
        ->assertJsonPath('data.status', 'pending')
        ->assertJsonPath('data.items.0.quantity', 2)
        ->assertJsonPath('data.total', 200);

    expect($product->refresh()->stock_quantity)->toBe(1);
    $orderId = $create->json('data.id');

    $this->withToken($token)
        ->getJson('/api/mobile/orders')
        ->assertOk()
        ->assertJsonPath('total', 1)
        ->assertJsonPath('data.0.id', $orderId);

    $this->withToken($token)
        ->getJson('/api/mobile/orders/'.$orderId)
        ->assertOk()
        ->assertJsonPath('data.order_reference', $create->json('data.order_reference'));
});
