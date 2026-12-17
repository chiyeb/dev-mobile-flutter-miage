import 'package:flutter/material.dart';

import 'package:dev_mobile_flutter_miage/activity_repository.dart';
import 'package:dev_mobile_flutter_miage/cart_repository.dart';
import 'package:dev_mobile_flutter_miage/theme/app_theme.dart';
import 'package:dev_mobile_flutter_miage/widgets/activity_image.dart';

/// Hero tag shared by the activities carousel card and this page's image.
String activityHeroTag(Activity activity) => 'activity-image-${activity.id}';

class ActivityDetailPage extends StatefulWidget {
  const ActivityDetailPage({
    super.key,
    required this.activity,
    this.userId,
    this.cartRepository,
  });

  final Activity activity;
  final String? userId;
  final CartRepository? cartRepository;

  @override
  State<ActivityDetailPage> createState() => _ActivityDetailPageState();
}

class _ActivityDetailPageState extends State<ActivityDetailPage> {
  bool _isAdding = false;

  Future<void> _onAddToCart() async {
    final userId = widget.userId ?? '';
    if (userId.isEmpty) {
      debugPrint('Cannot add activity to cart: userId is empty.');
      return;
    }

    setState(() {
      _isAdding = true;
    });

    try {
      final repository = widget.cartRepository ?? FirestoreCartRepository();
      await repository.addToCart(userId, widget.activity);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Activité ajoutée au panier')),
        );
    } catch (error) {
      debugPrint('Error adding activity to cart: $error');
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text("Impossible d'ajouter l'activité au panier."),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isAdding = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Détail de l'activité")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: Hero(
                        tag: activityHeroTag(activity),
                        child: ActivityImage(imageUrl: activity.imageUrl),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      key: const Key('detail_category'),
                      avatar: Icon(
                        Icons.category_outlined,
                        size: 18,
                        color: colorScheme.onPrimaryContainer,
                      ),
                      label: Text(
                        activity.category.isNotEmpty
                            ? activity.category
                            : 'Non précisée',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(activity.title, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    activity.formattedPrice,
                    key: const Key('detail_price'),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colorScheme.tertiary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Card(
                    child: Column(
                      children: [
                        _InfoTile(
                          icon: Icons.place_outlined,
                          label: 'Lieu',
                          value: activity.location,
                          valueKey: const Key('detail_location'),
                        ),
                        const Divider(indent: 72),
                        _InfoTile(
                          icon: Icons.group_outlined,
                          label: 'Nombre maximum de personnes',
                          value: '${activity.maxPeople} personnes',
                          valueKey: const Key('detail_max_people'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLowest,
          border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        ),
        child: SafeArea(
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    OutlinedButton(
                      key: const Key('detail_back_button'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Retour'),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('detail_add_to_cart_button'),
                        onPressed: _isAdding ? null : _onAddToCart,
                        icon: _isAdding
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Icon(Icons.add_shopping_cart),
                        label: const Text(
                          'Ajouter au panier',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueKey,
  });

  final IconData icon;
  final String label;
  final String value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, color: colorScheme.onPrimaryContainer),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  key: valueKey,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
