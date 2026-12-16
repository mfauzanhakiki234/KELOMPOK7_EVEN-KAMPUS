import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Mengonversi link Google Drive / Google Images menjadi URL gambar langsung
/// agar dapat dimuat oleh [Image.network].
String normalizeBannerUrl(String rawUrl) {
  final trimmed = rawUrl.trim();
  if (trimmed.isEmpty) return '';

  final uri = Uri.tryParse(trimmed);
  if (uri == null) return trimmed;

  // Tangani link redirect Google Images: google.com/imgres?imgurl=...
  if (uri.host.contains('google.') && uri.path.contains('imgres')) {
    final imgUrl = uri.queryParameters['imgurl'];
    if (imgUrl != null && imgUrl.isNotEmpty) {
      return imgUrl;
    }
  }

  // Tangani link share Google Drive: drive.google.com/file/d/<ID>/view
  if (uri.host.contains('drive.google.com')) {
    final segments = uri.pathSegments;
    final dIndex = segments.indexOf('d');
    if (dIndex != -1 && dIndex + 1 < segments.length) {
      final fileId = segments[dIndex + 1];
      return 'https://drive.google.com/uc?export=view&id=$fileId';
    }
    final queryId = uri.queryParameters['id'];
    if (queryId != null && queryId.isNotEmpty) {
      return 'https://drive.google.com/uc?export=view&id=$queryId';
    }
  }

  return trimmed;
}

/// Widget banner event yang menyesuaikan rasio ukuran asli foto
/// agar gambar tidak terpotong (baik dari file lokal maupun link Google/URL).
class EventBannerImage extends StatelessWidget {
  final Uint8List? bannerBytes;
  final String? bannerUrl;
  final double maxHeight;
  final double placeholderHeight;
  final BorderRadius borderRadius;
  final bool showPlaceholder;

  const EventBannerImage({
    super.key,
    this.bannerBytes,
    this.bannerUrl,
    this.maxHeight = 420,
    this.placeholderHeight = 160,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.showPlaceholder = false,
  });

  bool get _hasImage =>
      bannerBytes != null || (bannerUrl != null && bannerUrl!.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (!_hasImage && !showPlaceholder) {
      return const SizedBox.shrink();
    }

    Widget child;
    if (bannerBytes != null) {
      child = Container(
        width: double.infinity,
        color: colorScheme.primary.withAlpha(14),
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Image.memory(
          bannerBytes!,
          width: double.infinity,
          fit: BoxFit.contain,
        ),
      );
    } else if (bannerUrl != null && bannerUrl!.trim().isNotEmpty) {
      final resolvedUrl = normalizeBannerUrl(bannerUrl!);
      child = Container(
        width: double.infinity,
        color: colorScheme.primary.withAlpha(14),
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Image.network(
          resolvedUrl,
          width: double.infinity,
          fit: BoxFit.contain,
          loadingBuilder: (context, imageChild, loadingProgress) {
            if (loadingProgress == null) return imageChild;
            return SizedBox(
              height: placeholderHeight,
              width: double.infinity,
              child: const Center(child: CircularProgressIndicator()),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: placeholderHeight,
              width: double.infinity,
              color: colorScheme.errorContainer.withAlpha(120),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.broken_image_outlined,
                    size: 36,
                    color: colorScheme.error,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Gambar tidak dapat dimuat dari link tersebut.\n'
                    'Pastikan link bersifat publik atau gambar langsung.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onErrorContainer,
                        ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    } else {
      child = Container(
        height: placeholderHeight,
        width: double.infinity,
        color: colorScheme.primary.withAlpha(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 40,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              'Belum ada foto banner dipilih',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: child,
    );
  }
}
