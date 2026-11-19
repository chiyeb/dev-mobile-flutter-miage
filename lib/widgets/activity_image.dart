import 'dart:typed_data';

import 'package:flutter/material.dart';

class ActivityImage extends StatelessWidget {
  const ActivityImage({super.key, required this.imageUrl});

  final String imageUrl;

  Widget _buildPlaceholder(ColorScheme colorScheme) {
    return ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.image_outlined,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }

  Uint8List? _tryDecodeDataUri(String uri) {
    try {
      final bytes = UriData.parse(uri).contentAsBytes();
      return bytes.isEmpty ? null : bytes;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (imageUrl.isEmpty) {
      return _buildPlaceholder(colorScheme);
    }

    if (imageUrl.startsWith('data:')) {
      final bytes = _tryDecodeDataUri(imageUrl);
      if (bytes == null) {
        return _buildPlaceholder(colorScheme);
      }
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildPlaceholder(colorScheme),
      );
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        return _buildPlaceholder(colorScheme);
      },
      errorBuilder: (context, error, stackTrace) =>
          _buildPlaceholder(colorScheme),
    );
  }
}
