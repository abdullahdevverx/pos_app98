import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/storage/session_manager.dart';
import '../controllers/cart_controller.dart';
import '../controllers/product_repository.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/pages/login_page.dart';
import '../widgets/product_card.dart';
import '../widgets/cart_item_tile.dart';

class DashboardPage extends StatefulWidget {
  static const route = '/dashboard';
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _search = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final email = context.read<SessionManager>().email!;
    context.read<CartController>().attachUser(email);
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<ProductRepository>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('POS Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Toggle dark mode',
            onPressed: () => context.read<SessionManager>().toggleDarkMode(),
            icon: const Icon(Icons.brightness_6),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await context.read<SessionManager>().logout();
              if (!mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                  context, LoginPage.route, (r) => false);
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Search field
            TextField(
              controller: _search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search products',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            // Product grid
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final filtered = repo.products
                      .where((p) => p.name
                      .toLowerCase()
                      .contains(_search.text.toLowerCase()))
                      .toList();

                  final crossAxisCount = constraints.maxWidth > 900
                      ? 4
                      : constraints.maxWidth > 600
                      ? 3
                      : 2;

                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.1,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => ProductCard(product: filtered[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const _CartBar(),
    );
  }
}

class _CartBar extends StatelessWidget {
  const _CartBar();

  @override
  Widget build(BuildContext context) {
    final repo = context.read<ProductRepository>();
    final screenWidth = MediaQuery.of(context).size.width;

    return Consumer<CartController>(
      builder: (_, cart, __) {
        final map = cart.items; // productId -> qty
        double subtotal = 0;
        final tiles = <Widget>[];
        map.forEach((pid, qty) {
          final p = repo.products.firstWhere((e) => e.id == pid);
          subtotal += p.price * qty;
          tiles.add(CartItemTile(product: p, qty: qty));
        });
        final tax = subtotal * 0.10;
        final total = subtotal + tax;

        // Adaptive cart list height
        final listHeight = tiles.isEmpty
            ? 0.0
            : (screenWidth < 400
            ? 80.0
            : screenWidth < 600
            ? 100.0
            : 120.0);

        return SafeArea(
          child: Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Cart header
                  Row(
                    children: [
                      const Icon(Icons.shopping_cart),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Cart (${map.length} items)',
                          style: Theme.of(context).textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Totals row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Text('Subtotal: ' + Fmt.money(subtotal)),
                        const SizedBox(width: 12),
                        Text('Tax (10%): ' + Fmt.money(tax)),
                        const SizedBox(width: 12),
                        Text(
                          'Grand: ' + Fmt.money(total),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),

                  // Horizontal cart items (adaptive height)
                  if (tiles.isNotEmpty) const SizedBox(height: 8),
                  if (tiles.isNotEmpty)
                    SizedBox(
                      height: listHeight,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (_, i) => tiles[i],
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemCount: tiles.length,
                      ),
                    ),

                  const SizedBox(height: 8),

                  // Action buttons
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: map.isEmpty ? null : () => cart.clear(),
                        icon: const Icon(Icons.delete_sweep),
                        label: const Text('Clear Cart'),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: map.isEmpty
                            ? null
                            : () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Confirm Checkout'),
                              content: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    ...map.entries.map((e) {
                                      final p = repo.products.firstWhere(
                                              (x) => x.id == e.key);
                                      return ListTile(
                                        dense: true,
                                        title: Text(p.name),
                                        trailing: Text(
                                            'x${e.value}  •  ' +
                                                Fmt.money(
                                                    p.price * e.value)),
                                      );
                                    }),
                                    const Divider(),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                              'Subtotal: ' +
                                                  Fmt.money(subtotal)),
                                          Text(
                                              'Tax (10%): ' + Fmt.money(tax)),
                                          Text(
                                            'Grand Total: ' +
                                                Fmt.money(total),
                                            style: const TextStyle(
                                                fontWeight:
                                                FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel')),
                                FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Confirm')),
                              ],
                            ),
                          );
                          if (ok == true) {
                            await cart.clear();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content:
                                      Text('Checkout successful')));
                            }
                          }
                        },
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Checkout'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
