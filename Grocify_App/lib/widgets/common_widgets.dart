// lib/widgets/common_widgets.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../utils/constants.dart';

// ── Green gradient button ─────────────────────────────────────────────────────
class GrocifyButton extends StatelessWidget {
  final String    label;
  final VoidCallback? onPressed;
  final bool      loading;
  final IconData? icon;
  final Color?    color;

  const GrocifyButton({super.key, required this.label, this.onPressed,
    this.loading = false, this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, height: 52,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color ?? AppConstants.primary, (color ?? AppConstants.primary).withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: (color ?? AppConstants.primary).withOpacity(0.35),
            blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: loading ? null : onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: loading
                ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Row(mainAxisSize: MainAxisSize.min, children: [
                    if (icon != null) ...[Icon(icon, color: Colors.white, size: 20),
                      const SizedBox(width: 8)],
                    Text(label, style: const TextStyle(color: Colors.white,
                        fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
                  ]),
          ),
        ),
      ),
    );
  }
}

// ── Cached network image with placeholder ─────────────────────────────────────
class GrocifyImage extends StatelessWidget {
  final String? url;
  final double? width, height;
  final BoxFit fit;
  final BorderRadius? radius;

  const GrocifyImage({super.key, this.url, this.width, this.height,
    this.fit = BoxFit.cover, this.radius});

  @override
  Widget build(BuildContext context) {
    Widget img = url != null && url!.isNotEmpty
        ? CachedNetworkImage(
            imageUrl:    url!,
            width:       width, height: height, fit: fit,
            placeholder: (_, __) => Container(color: AppConstants.primaryPale,
                child: const Center(child: CircularProgressIndicator(
                  color: AppConstants.primaryLight, strokeWidth: 2))),
            errorWidget: (_, __, ___) => Container(color: AppConstants.primaryPale,
                child: const Icon(Icons.image_not_supported_outlined,
                    color: AppConstants.textLight)),
          )
        : Container(color: AppConstants.primaryPale,
            width: width, height: height,
            child: const Icon(Icons.image_not_supported_outlined, color: AppConstants.textLight));

    if (radius != null) return ClipRRect(borderRadius: radius!, child: img);
    return img;
  }
}

// ── Rating stars ──────────────────────────────────────────────────────────────
class RatingStars extends StatelessWidget {
  final double rating;
  final int count;
  final double size;
  const RatingStars({super.key, required this.rating, this.count = 0, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      ...List.generate(5, (i) => Icon(
        i < rating.floor() ? Icons.star_rounded
            : (i < rating ? Icons.star_half_rounded : Icons.star_border_rounded),
        color: AppConstants.accentYellow, size: size,
      )),
      if (count > 0) ...[
        const SizedBox(width: 4),
        Text('($count)', style: TextStyle(color: AppConstants.textGrey, fontSize: size - 2, fontFamily: 'Poppins')),
      ],
    ]);
  }
}

// ── Discount badge ────────────────────────────────────────────────────────────
class DiscountBadge extends StatelessWidget {
  final int percent;
  const DiscountBadge({super.key, required this.percent});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(color: AppConstants.accent, borderRadius: BorderRadius.circular(6)),
    child: Text('-$percent%', style: const TextStyle(
        color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
  );
}

// ── Section header ────────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700,
          color: AppConstants.textDark, fontFamily: 'Poppins')),
      if (actionLabel != null)
        GestureDetector(
          onTap: onAction,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppConstants.primaryPale,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(actionLabel!, style: const TextStyle(color: AppConstants.primary,
                fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
          ),
        ),
    ]),
  );
}

// ── Empty state widget ────────────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String   title;
  final String   subtitle;
  final String?  buttonLabel;
  final VoidCallback? onButton;

  const EmptyState({super.key, required this.icon, required this.title,
    required this.subtitle, this.buttonLabel, this.onButton});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 100, height: 100,
          decoration: BoxDecoration(color: AppConstants.primaryPale, shape: BoxShape.circle),
          child: Icon(icon, size: 48, color: AppConstants.primaryLight),
        ),
        const SizedBox(height: 20),
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700,
            color: AppConstants.textDark, fontFamily: 'Poppins')),
        const SizedBox(height: 8),
        Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(
            fontSize: 14, color: AppConstants.textGrey, fontFamily: 'Poppins')),
        if (buttonLabel != null) ...[
          const SizedBox(height: 24),
          SizedBox(width: 160, child: GrocifyButton(label: buttonLabel!, onPressed: onButton)),
        ],
      ]),
    ),
  );
}
