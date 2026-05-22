import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/widgets/sf_gradient_button.dart';
import '../../../../core/error/failure_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/create_review_cubit.dart';

class ReviewFormSheet extends StatefulWidget {
  final String providerId;
  final String providerName;

  const ReviewFormSheet({
    super.key,
    required this.providerId,
    required this.providerName,
  });

  @override
  State<ReviewFormSheet> createState() => _ReviewFormSheetState();
}

class _ReviewFormSheetState extends State<ReviewFormSheet> {
  final _commentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  double _rating = 0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_rating == 0) return;

    context.read<CreateReviewCubit>().submit(
          providerId: widget.providerId,
          rating: _rating,
          comment: _commentController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<CreateReviewCubit, CreateReviewState>(
      listener: (context, state) {
        if (state is CreateReviewSuccess) {
          Navigator.of(context).pop(state.review);
        }
        if (state is CreateReviewError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.failure.localizedMessage(l10n)),
              backgroundColor: AppColors.coral,
            ),
          );
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.xxl,
          right: AppSpacing.xxl,
          top: AppSpacing.lg,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xxl,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.disabled,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              Text(l10n.review_rate_provider(widget.providerName), style: AppTextStyles.titleLarge),
              const SizedBox(height: AppSpacing.xxl),

              // Star rating
              Text(l10n.review_your_rating, style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              _StarRatingInput(
                rating: _rating,
                onChanged: (value) => setState(() => _rating = value),
              ),
              if (_rating == 0) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.review_select_rating,
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.coral),
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),

              // Comment
              Text(l10n.review_your_review, style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _commentController,
                maxLines: 4,
                maxLength: 1000,
                decoration: InputDecoration(
                  hintText: l10n.review_share_hint,
                  hintStyle: AppTextStyles.bodyMedium,
                  filled: true,
                  fillColor: AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.amber, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.all(AppSpacing.lg),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.review_required;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Submit
              BlocBuilder<CreateReviewCubit, CreateReviewState>(
                builder: (context, state) {
                  return SfGradientButton(
                    text: l10n.review_submit,
                    icon: Icons.send_rounded,
                    isLoading: state is CreateReviewLoading,
                    onPressed: _rating > 0 ? _submit : null,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StarRatingInput extends StatelessWidget {
  final double rating;
  final ValueChanged<double> onChanged;

  const _StarRatingInput({
    required this.rating,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (index) {
        final starValue = index + 1.0;
        return GestureDetector(
          onTap: () => onChanged(starValue),
          child: Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Icon(
              starValue <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 40,
              color: starValue <= rating ? AppColors.amber : AppColors.disabled,
            ),
          ),
        );
      }),
    );
  }
}
