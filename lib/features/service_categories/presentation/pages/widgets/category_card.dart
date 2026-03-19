import 'package:flutter/material.dart';
import '../../../../../core/config/theme/app_colors.dart';
import '../../../../../core/config/theme/app_spacing.dart';
import '../../../../../core/config/theme/app_text_styles.dart';
import '../../../../../core/widgets/sf_card.dart';
import '../../../domain/entities/category_entity.dart';

/// Card displaying a service category with colored icon container.
class CategoryCard extends StatelessWidget {
  final CategoryEntity category;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = category.colorValue != null
        ? Color(category.colorValue!).withValues(alpha: 0.12)
        : AppColors.amber.withValues(alpha: 0.12);

    return SfCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Center(
              child: category.emoji != null
                  ? Text(
                      category.emoji!,
                      style: const TextStyle(fontSize: 28),
                    )
                  : Icon(
                      Icons.home_repair_service,
                      size: 28,
                      color: category.colorValue != null
                          ? Color(category.colorValue!)
                          : AppColors.amber,
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            category.name,
            style: AppTextStyles.titleSmall,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            '${category.providerCount} providers',
            style: AppTextStyles.labelSmall,
          ),
        ],
      ),
    );
  }
}
