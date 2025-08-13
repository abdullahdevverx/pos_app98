import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/product.dart';
import '../controllers/cart_controller.dart';
import '../../../core/utils/formatters.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final qty = cart.qtyOf(product.id);
    return Card(
      elevation: 0.5,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: Icon(Icons.inventory_2, size: 48, color: Theme.of(context).colorScheme.primary),
              ),
            ),
            Text(product.name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(Fmt.money(product.price)),
            const SizedBox(height: 8),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: () => context.read<CartController>().add(product),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Add to Cart'),
                ),
                const Spacer(),
                if (qty > 0) Text('In cart: $qty')
              ],
            )
          ],
        ),
      ),
    );
  }
}