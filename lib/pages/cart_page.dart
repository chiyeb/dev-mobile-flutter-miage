import 'package:flutter/material.dart';

import 'package:dev_mobile_flutter_miage/cart_repository.dart';
import 'package:dev_mobile_flutter_miage/theme/app_theme.dart';
import 'package:dev_mobile_flutter_miage/widgets/activity_image.dart';
import 'package:dev_mobile_flutter_miage/widgets/state_message.dart';

class CartPage extends StatefulWidget {
  const CartPage({
    super.key,
    required this.userId,
    required this.cartRepository,
  });

  final String userId;
  final CartRepository cartRepository;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<CartItem> _items = const <CartItem>[];
  final Set<String> _removingIds = <String>{};
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    try {
      final items = await widget.cartRepository.fetchCart(widget.userId);
      if (!mounted) {
        return;
      }
      setState(() {
        _items = items;
        _isLoading = false;
        _hasError = false;
      });
    } catch (error) {
      debugPrint('Error loading cart: $error');
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _onRemoveItem(CartItem item) async {
    if (_removingIds.contains(item.id)) {
      return;
    }

    setState(() {
      _removingIds.add(item.id);
    });

    try {
      await widget.cartRepository.removeFromCart(widget.userId, item.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _items = _items.where((entry) => entry.id != item.id).toList();
      });
    } catch (error) {
      debugPrint('Error removing cart item "${item.id}": $error');
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text("Impossible de retirer l'activité du panier."),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _removingIds.remove(item.id);
        });
      }
    }
  }

  Widget _buildContent(ThemeData theme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasError) {
      return const StateMessage(
        icon: Icons.cloud_off_outlined,
        message: 'Impossible de charger le panier.',
        isError: true,
      );
    }

    if (_items.isEmpty) {
      return const StateMessage(
        icon: Icons.shopping_cart_outlined,
        message: 'Votre panier est vide.',
      );
    }

    return ListView.separated(
      key: const Key('cart_list'),
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final item = _items[index];
        final isRemoving = _removingIds.contains(item.id);
        return _CartItemCard(
          key: Key('cart_item_${item.id}'),
          item: item,
          isRemoving: isRemoving,
          onRemove: () => _onRemoveItem(item),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalFormatted = CartRepository.formatPrice(
      CartRepository.calculateTotal(_items),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
        child: Column(
          children: [
            Expanded(child: _buildContent(theme)),
            Container(
              key: const Key('cart_total_section'),
              width: double.infinity,
              margin: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: colorScheme.outlineVariant),
                boxShadow: appShadow(colorScheme),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md + 4,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Total général', style: theme.textTheme.titleMedium),
                      Text(
                        '${_items.length} activité${_items.length > 1 ? 's' : ''}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    totalFormatted,
                    key: const Key('cart_total'),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colorScheme.tertiary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    super.key,
    required this.item,
    required this.isRemoving,
    required this.onRemove,
  });

  final CartItem item;
  final bool isRemoving;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: SizedBox(
                width: 72,
                height: 72,
                child: ActivityImage(imageUrl: item.imageUrl),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.title,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          item.location,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    item.formattedPrice,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorScheme.tertiary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: Key('remove_cart_item_${item.id}'),
              icon: const Icon(Icons.close),
              tooltip: 'Retirer du panier',
              onPressed: isRemoving ? null : onRemove,
            ),
          ],
        ),
      ),
    );
  }
}
