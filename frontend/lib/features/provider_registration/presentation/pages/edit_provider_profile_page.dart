import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/failure_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/widgets/sf_gradient_button.dart';
import '../../../../core/widgets/sf_text_field.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/my_provider_entity.dart';
import '../../domain/entities/update_provider_params.dart';
import '../../domain/usecases/update_my_provider_usecase.dart';

// ── Inline Cubit for this page ──

abstract class _EditState {}

class _EditInitial extends _EditState {}

class _EditLoading extends _EditState {}

class _EditSuccess extends _EditState {
  final MyProviderEntity provider;
  _EditSuccess(this.provider);
}

class _EditError extends _EditState {
  final Failure failure;
  _EditError(this.failure);
}

class _EditProviderCubit extends Cubit<_EditState> {
  final UpdateMyProviderUseCase _useCase;

  _EditProviderCubit(this._useCase) : super(_EditInitial());

  Future<void> update(UpdateProviderParams params) async {
    emit(_EditLoading());
    final result = await _useCase(params);
    result.fold(
      (failure) => emit(_EditError(failure)),
      (provider) => emit(_EditSuccess(provider)),
    );
  }
}

// ── Page ──

class EditProviderProfilePage extends StatefulWidget {
  final MyProviderEntity provider;

  const EditProviderProfilePage({super.key, required this.provider});

  @override
  State<EditProviderProfilePage> createState() =>
      _EditProviderProfilePageState();
}

class _EditProviderProfilePageState extends State<EditProviderProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _phoneController;
  late final TextEditingController _bioController;
  late final TextEditingController _specialtyController;
  late final _EditProviderCubit _cubit;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.provider.name);
    _descriptionController =
        TextEditingController(text: widget.provider.description ?? '');
    _phoneController =
        TextEditingController(text: widget.provider.phone ?? '');
    _bioController = TextEditingController(text: widget.provider.bio ?? '');
    _specialtyController =
        TextEditingController(text: widget.provider.specialty ?? '');
    _cubit = _EditProviderCubit(sl<UpdateMyProviderUseCase>());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _specialtyController.dispose();
    _cubit.close();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _cubit.update(UpdateProviderParams(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      bio: _bioController.text.trim().isEmpty
          ? null
          : _bioController.text.trim(),
      specialty: _specialtyController.text.trim().isEmpty
          ? null
          : _specialtyController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<_EditProviderCubit, _EditState>(
        listener: (context, state) {
          if (state is _EditSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.edit_provider_updated),
                backgroundColor: AppColors.emerald,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
            context.pop(true);
          } else if (state is _EditError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.failure.localizedMessage(l10n)),
                backgroundColor: AppColors.coral,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.offWhite,
          body: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back,
                              size: 20, color: AppColors.navy),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(l10n.edit_provider_title,
                          style: AppTextStyles.headlineSmall),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxl),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          SfTextField(
                            controller: _nameController,
                            hint: l10n.edit_provider_name_hint,
                            prefixIcon: const Icon(Icons.person_outline,
                                color: AppColors.textSecondary),
                            validator: (v) => v == null || v.trim().isEmpty
                                ? l10n.edit_provider_name_required
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          SfTextField(
                            controller: _specialtyController,
                            hint: l10n.edit_provider_specialty_hint,
                            prefixIcon: const Icon(Icons.work_outline,
                                color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          SfTextField(
                            controller: _phoneController,
                            hint: l10n.edit_provider_phone_hint,
                            prefixIcon: const Icon(Icons.phone_outlined,
                                color: AppColors.textSecondary),
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          SfTextField(
                            controller: _descriptionController,
                            hint: l10n.edit_provider_description_hint,
                            maxLines: 3,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          SfTextField(
                            controller: _bioController,
                            hint: l10n.edit_provider_bio_hint,
                            maxLines: 5,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Save button
                Padding(
                  padding: EdgeInsets.only(
                    left: AppSpacing.xxl,
                    right: AppSpacing.xxl,
                    bottom: MediaQuery.of(context).padding.bottom +
                        AppSpacing.lg,
                  ),
                  child: BlocBuilder<_EditProviderCubit, _EditState>(
                    builder: (context, state) {
                      return SfGradientButton(
                        text: l10n.common_save_changes,
                        isLoading: state is _EditLoading,
                        onPressed: _save,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
