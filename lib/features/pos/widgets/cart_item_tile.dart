import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/product.dart';
import '../controllers/cart_controller.dart';
import '../../../core/utils/formatters.dart';

class CartItemTile extends StatelessWidget {
  final Product product;
  final int qty;
  const CartItemTile({super.key, required this.product, required this.qty});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<CartController>();
    return Container(
      width: 300,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(product.name, style: Theme.of(context).textTheme.titleMedium)),
              IconButton(onPressed: () => controller.remove(product.id), icon: const Icon(Icons.close))
            ],
          ),
          const SizedBox(height: 6),
          Text('Price: ' + Fmt.money(product.price)),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                onPressed: () => controller.setQty(product.id, qty - 1),
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () => controller.setQty(product.id, qty + 1),
                icon: const Icon(Icons.add_circle_outline),
              ),
              const Spacer(),
              Text('Subtotal: ' + Fmt.money(product.price * qty)),
            ],
          ),
        ],
      ),
    );
  }
}