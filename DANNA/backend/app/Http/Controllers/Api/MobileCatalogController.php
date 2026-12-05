<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\Product;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class MobileCatalogController extends Controller
{
    public function products(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'search' => ['nullable', 'string', 'max:100'],
            'category_id' => ['nullable', 'integer', 'exists:product_categories,id'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:50'],
        ]);

        $query = Product::query()
            ->where('is_visible', true)
            ->where('is_available', true)
            ->with('category:id,name')
            ->orderBy('name');

        if (! empty($validated['category_id'])) {
            $query->where('product_category_id', $validated['category_id']);
        }

        if (! empty($validated['search'])) {
            $term = '%'.mb_strtolower(trim($validated['search'])).'%';
            $query->where(function (Builder $search) use ($term): void {
                $search
                    ->whereRaw('LOWER(name) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(description) LIKE ?', [$term]);
            });
        }

        $products = $query
            ->paginate((int) ($validated['per_page'] ?? 15))
            ->through(fn (Product $product): array => $this->productPayload($product));

        return response()->json($products);
    }

    public function product(int $product): JsonResponse
    {
        $record = Product::query()
            ->where('is_visible', true)
            ->where('is_available', true)
            ->with('category:id,name')
            ->findOrFail($product);

        return response()->json(['data' => $this->productPayload($record)]);
    }

    public function orders(Request $request): JsonResponse
    {
        $orders = $request->user()->orders()
            ->with('items')
            ->latest('id')
            ->paginate(15);

        return response()->json($orders);
    }

    public function order(Request $request, int $order): JsonResponse
    {
        $record = $request->user()->orders()->with('items')->findOrFail($order);

        return response()->json(['data' => $this->orderPayload($record)]);
    }

    public function createOrder(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'items' => ['required', 'array', 'min:1', 'max:50'],
            'items.*.product_id' => ['required', 'integer', 'distinct'],
            'items.*.quantity' => ['required', 'integer', 'min:1', 'max:100'],
            'customer_name' => ['required', 'string', 'max:255'],
            'customer_phone' => ['required', 'string', 'max:32'],
            'delivery_address' => ['required', 'string', 'max:1000'],
            'notes' => ['sometimes', 'nullable', 'string', 'max:2000'],
        ]);

        $order = DB::transaction(function () use ($request, $validated): Order {
            $items = [];
            $subtotal = 0.0;

            foreach ($validated['items'] as $requestedItem) {
                $product = Product::query()->lockForUpdate()->findOrFail($requestedItem['product_id']);
                $quantity = (int) $requestedItem['quantity'];

                if (! $product->is_visible || ! $product->is_available || $product->stock_quantity < $quantity) {
                    throw ValidationException::withMessages([
                        'items' => ["Product {$product->name} is not available in the requested quantity."],
                    ]);
                }

                $unitPrice = (float) $product->price;
                $lineTotal = $unitPrice * $quantity;
                $subtotal += $lineTotal;
                $items[] = compact('product', 'quantity', 'unitPrice', 'lineTotal');
                $product->decrement('stock_quantity', $quantity);
            }

            $order = $request->user()->orders()->create([
                'order_reference' => 'DANNA-ORDER-'.Str::upper(Str::random(10)),
                'status' => 'pending',
                'customer_name' => $validated['customer_name'],
                'customer_phone' => $validated['customer_phone'],
                'delivery_address' => $validated['delivery_address'],
                'notes' => $validated['notes'] ?? null,
                'subtotal' => $subtotal,
                'total' => $subtotal,
                'currency' => 'SAR',
            ]);

            foreach ($items as $item) {
                $order->items()->create([
                    'product_id' => $item['product']->id,
                    'product_name' => $item['product']->name,
                    'unit_price' => $item['unitPrice'],
                    'quantity' => $item['quantity'],
                    'line_total' => $item['lineTotal'],
                ]);
            }

            return $order;
        });

        return response()->json(['data' => $this->orderPayload($order->load('items'))], 201);
    }

    private function productPayload(Product $product): array
    {
        return [
            'id' => $product->id,
            'name' => $product->name,
            'description' => $product->description,
            'price' => (float) $product->price,
            'stock_quantity' => (int) $product->stock_quantity,
            'is_available' => (bool) $product->is_available,
            'image_url' => $product->image_url,
            'category' => $product->category?->only(['id', 'name']),
        ];
    }

    private function orderPayload(Order $order): array
    {
        return [
            ...$order->only([
                'id',
                'order_reference',
                'status',
                'customer_name',
                'customer_phone',
                'delivery_address',
                'notes',
                'currency',
                'cancelled_at',
                'created_at',
                'updated_at',
            ]),
            'subtotal' => (float) $order->subtotal,
            'total' => (float) $order->total,
            'items' => $order->items->map(fn ($item): array => [
                'id' => $item->id,
                'product_id' => $item->product_id,
                'product_name' => $item->product_name,
                'unit_price' => (float) $item->unit_price,
                'quantity' => $item->quantity,
                'line_total' => (float) $item->line_total,
            ])->values()->all(),
        ];
    }
}
