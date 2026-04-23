import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/config/theme/app_colors.dart';

/// Paints provider markers to a [BitmapDescriptor]. Kept as pure painting
/// functions so both the map page and the inline map on the list page share
/// the same visual output via [MarkerIconCache].
class ProviderMarkerPainter {
  const ProviderMarkerPainter._();

  // Blue used for the live-tracking badge.
  static const Color _kTrackingColor = Color(0xFF1565C0);

  static Future<BitmapDescriptor> paint({
    String? avatarUrl,
    required String name,
    required bool isAvailable,
    required bool isSelected,
    bool isTracked = false,
  }) async {
    const double size = 96;
    const double borderWidth = 4;
    const double ringWidth = 3;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    if (isSelected) {
      final ringPaint = Paint()
        ..color = AppColors.amber.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringWidth * 2;
      canvas.drawCircle(
        const Offset(size / 2, size / 2),
        size / 2 - 2,
        ringPaint,
      );
    }

    final borderPaint = Paint()
      ..color = isAvailable ? AppColors.amber : AppColors.textSecondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2 - borderWidth / 2 - (isSelected ? ringWidth * 2 + 2 : 0),
      borderPaint,
    );

    final bgPaint = Paint()
      ..color = AppColors.offWhite
      ..style = PaintingStyle.fill;
    final innerRadius =
        size / 2 - borderWidth - (isSelected ? ringWidth * 2 + 2 : 0);
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      innerRadius,
      bgPaint,
    );

    bool drewImage = false;
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      final image = await _loadNetworkImage(avatarUrl);
      if (image != null) {
        final clipPath = Path()
          ..addOval(Rect.fromCircle(
            center: const Offset(size / 2, size / 2),
            radius: innerRadius - 1,
          ));
        canvas.save();
        canvas.clipPath(clipPath);
        final src = Rect.fromLTWH(
            0, 0, image.width.toDouble(), image.height.toDouble());
        final dst = Rect.fromCircle(
          center: const Offset(size / 2, size / 2),
          radius: innerRadius - 1,
        );
        canvas.drawImageRect(image, src, dst, Paint());
        canvas.restore();
        drewImage = true;
      }
    }

    if (!drewImage) {
      _drawInitials(canvas, name, size, innerRadius);
    }

    const dotRadius = 8.0;
    final dotX = size / 2 + innerRadius * math.cos(math.pi / 4);
    final dotY = size / 2 + innerRadius * math.sin(math.pi / 4);
    canvas.drawCircle(
      Offset(dotX, dotY),
      dotRadius,
      Paint()
        ..color = isAvailable ? AppColors.emerald : AppColors.textSecondary,
    );
    canvas.drawCircle(
      Offset(dotX, dotY),
      dotRadius,
      Paint()
        ..color = AppColors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    if (isTracked) {
      _drawTrackingBadge(canvas, size);
    }

    final picture = recorder.endRecording();
    final img = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();
    return BitmapDescriptor.bytes(bytes);
  }

  static Future<ui.Image?> _loadNetworkImage(String url) async {
    try {
      final imageProvider = NetworkImage(url);
      final stream = imageProvider.resolve(ImageConfiguration.empty);
      final completer = Completer<ui.Image?>();
      late ImageStreamListener listener;
      listener = ImageStreamListener(
        (info, _) {
          if (!completer.isCompleted) completer.complete(info.image);
        },
        onError: (error, stack) {
          if (!completer.isCompleted) completer.complete(null);
        },
      );
      stream.addListener(listener);
      final image = await completer.future
          .timeout(const Duration(seconds: 3), onTimeout: () => null);
      stream.removeListener(listener);
      return image;
    } catch (_) {
      return null;
    }
  }

  /// Paints an amber circle with a white count label — used for marker clusters.
  static Future<BitmapDescriptor> paintCluster(int count) async {
    const double size = 80;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Translucent halo.
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2,
      Paint()..color = AppColors.amber.withValues(alpha: 0.28),
    );

    // Solid amber disc.
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2 - 8,
      Paint()..color = AppColors.amber,
    );

    final label = count > 99 ? '99+' : '$count';
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: AppColors.white,
          fontSize: count > 9 ? 18 : 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        size / 2 - textPainter.width / 2,
        size / 2 - textPainter.height / 2,
      ),
    );

    final picture = recorder.endRecording();
    final img = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.bytes(byteData!.buffer.asUint8List());
  }

  /// Draws a small blue circle with a white upward-pointing arrow at the top
  /// of the marker bitmap to indicate live tracking.
  static void _drawTrackingBadge(Canvas canvas, double size) {
    const badgeRadius = 9.0;
    final cx = size / 2;
    const cy = badgeRadius + 1.5;

    // White halo so the badge stands out against any ring color beneath it.
    canvas.drawCircle(
      Offset(cx, cy),
      badgeRadius + 1.5,
      Paint()..color = AppColors.white,
    );
    canvas.drawCircle(
      Offset(cx, cy),
      badgeRadius,
      Paint()..color = _kTrackingColor,
    );

    // Upward-pointing navigation arrow.
    final path = Path()
      ..moveTo(cx, cy - 5.0)
      ..lineTo(cx - 4.0, cy + 3.5)
      ..lineTo(cx + 4.0, cy + 3.5)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.white);
  }

  static void _drawInitials(
    Canvas canvas,
    String name,
    double size,
    double innerRadius,
  ) {
    final initial =
        name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    final textPainter = TextPainter(
      text: TextSpan(
        text: initial,
        style: TextStyle(
          color: AppColors.navy,
          fontSize: innerRadius * 0.8,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        size / 2 - textPainter.width / 2,
        size / 2 - textPainter.height / 2,
      ),
    );
  }
}
