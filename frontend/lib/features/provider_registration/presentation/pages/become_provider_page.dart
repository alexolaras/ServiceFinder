import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/widgets/sf_gradient_button.dart';
import '../../../../core/widgets/sf_text_field.dart';
import '../../../../core/error/failure_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../map/domain/usecases/get_current_location_usecase.dart';
import '../../../service_categories/presentation/bloc/category_bloc.dart';
import '../../../service_categories/presentation/bloc/category_event.dart';
import '../../../service_categories/presentation/bloc/category_state.dart';
import '../../domain/entities/create_provider_params.dart';
import '../bloc/provider_registration_cubit.dart';

class BecomeProviderPage extends StatefulWidget {
  const BecomeProviderPage({super.key});

  @override
  State<BecomeProviderPage> createState() => _BecomeProviderPageState();
}

class _BecomeProviderPageState extends State<BecomeProviderPage> {
  final _pageController = PageController();
  int _currentStep = 0;
  static const _totalSteps = 5;

  // Step 1: Basic info
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _specialtyController = TextEditingController();

  // Step 2: Category
  String? _selectedCategoryId;

  // Step 3: Location
  double? _latitude;
  double? _longitude;
  String? _locationCoords;
  bool _locationLoading = true;

  // Step 4: Description & bio
  final _descriptionController = TextEditingController();
  final _bioController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _prefillFromProfile();
    _fetchLocation();
    // Ensure categories are loaded
    context.read<CategoryBloc>().add(const CategoriesFetchRequested());
  }

  void _prefillFromProfile() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      _nameController.text = authState.user.name;
      if (authState.user.phone != null) {
        _phoneController.text = authState.user.phone!;
      }
    }
  }

  Future<void> _fetchLocation() async {
    final result =
        await sl<GetCurrentLocationUseCase>().call(const NoParams());

    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() {
          _locationCoords = null;
          _locationLoading = false;
        });
      },
      (location) {
        setState(() {
          _latitude = location.latitude;
          _longitude = location.longitude;
          _locationCoords =
              '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}';
          _locationLoading = false;
        });
      },
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _specialtyController.dispose();
    _descriptionController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (!_validateCurrentStep()) return;
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _nameController.text.trim().isNotEmpty;
      case 1:
        return _selectedCategoryId != null;
      case 2:
        return _latitude != null && _longitude != null;
      case 3:
        return true; // Description and bio are optional
      case 4:
        return true; // Review step
      default:
        return true;
    }
  }

  void _submit() {
    final params = CreateProviderParams(
      name: _nameController.text.trim(),
      categoryId: _selectedCategoryId!,
      latitude: _latitude!,
      longitude: _longitude!,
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
    );
    context.read<ProviderRegistrationCubit>().submit(params);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<ProviderRegistrationCubit, ProviderRegistrationState>(
      listener: (context, state) {
        if (state is ProviderRegistrationSuccess) {
          // Refresh auth state to pick up new role
          context.read<AuthBloc>().add(const AuthCheckCachedUser());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.register_provider_success),
              backgroundColor: AppColors.emerald,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
          context.pop();
        } else if (state is ProviderRegistrationError) {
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
                      onTap: () => _currentStep > 0
                          ? _previousStep()
                          : context.pop(),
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
                    Expanded(
                      child: Text(l10n.register_provider_title,
                          style: AppTextStyles.headlineSmall),
                    ),
                    Text(
                      l10n.register_provider_step_counter(_currentStep + 1, _totalSteps),
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ),

              // Step indicators
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: Row(
                  children: List.generate(_totalSteps, (index) {
                    return Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.only(
                            right: index < _totalSteps - 1 ? 4 : 0),
                        decoration: BoxDecoration(
                          color: index <= _currentStep
                              ? AppColors.amber
                              : AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // Pages
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildBasicInfoStep(),
                    _buildCategoryStep(),
                    _buildLocationStep(),
                    _buildDescriptionStep(),
                    _buildReviewStep(),
                  ],
                ),
              ),

              // Bottom button
              Padding(
                padding: EdgeInsets.only(
                  left: AppSpacing.xxl,
                  right: AppSpacing.xxl,
                  bottom:
                      MediaQuery.of(context).padding.bottom + AppSpacing.lg,
                ),
                child: BlocBuilder<ProviderRegistrationCubit,
                    ProviderRegistrationState>(
                  builder: (context, state) {
                    final isLastStep = _currentStep == _totalSteps - 1;
                    return SfGradientButton(
                      text: isLastStep ? l10n.register_provider_submit : l10n.common_continue,
                      isLoading: state is ProviderRegistrationLoading,
                      onPressed: isLastStep ? _submit : _nextStep,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoStep() {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.register_provider_basic_title, style: AppTextStyles.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.register_provider_basic_subtitle,
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xxxl),
          SfTextField(
            controller: _nameController,
            hint: l10n.register_provider_name_hint,
            prefixIcon: const Icon(Icons.person_outline,
                color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.lg),
          SfTextField(
            controller: _phoneController,
            hint: l10n.register_provider_phone_hint,
            prefixIcon: const Icon(Icons.phone_outlined,
                color: AppColors.textSecondary),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: AppSpacing.lg),
          SfTextField(
            controller: _specialtyController,
            hint: l10n.register_provider_specialty_hint,
            prefixIcon: const Icon(Icons.work_outline,
                color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryStep() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.register_provider_category_title, style: AppTextStyles.headlineMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.register_provider_category_subtitle,
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Expanded(
          child: BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, state) {
              if (state is CategoryLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.amber),
                );
              }
              if (state is CategoryLoaded) {
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                  ),
                  itemCount: state.categories.length,
                  itemBuilder: (context, index) {
                    final category = state.categories[index];
                    final isSelected =
                        _selectedCategoryId == category.id;
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _selectedCategoryId = category.id),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius:
                              BorderRadius.circular(AppRadius.lg),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.amber
                                : AppColors.border,
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: isSelected ? AppShadows.card : null,
                        ),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              category.emoji ?? '',
                              style: const TextStyle(fontSize: 28),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              category.name,
                              style: AppTextStyles.titleSmall.copyWith(
                                color: isSelected
                                    ? AppColors.navy
                                    : AppColors.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }
              if (state is CategoryError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.failure.localizedMessage(l10n), style: AppTextStyles.bodyMedium),
                      const SizedBox(height: AppSpacing.lg),
                      TextButton(
                        onPressed: () => context
                            .read<CategoryBloc>()
                            .add(const CategoriesFetchRequested()),
                        child: Text(l10n.common_retry),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLocationStep() {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.register_provider_location_title, style: AppTextStyles.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.register_provider_location_subtitle,
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xxl),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.amber.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: _locationLoading
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(
                            color: AppColors.amber,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(
                          _latitude != null
                              ? Icons.location_on
                              : Icons.location_off,
                          color: AppColors.amber,
                          size: 32,
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  _latitude != null
                      ? l10n.register_provider_location_detected
                      : l10n.register_provider_location_unavailable,
                  style: AppTextStyles.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _locationLoading
                      ? l10n.register_provider_location_detecting
                      : (_locationCoords ?? l10n.register_provider_location_undetected),
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                if (_latitude == null && !_locationLoading) ...[
                  const SizedBox(height: AppSpacing.lg),
                  TextButton.icon(
                    onPressed: () {
                      setState(() => _locationLoading = true);
                      _fetchLocation();
                    },
                    icon:
                        const Icon(Icons.refresh, color: AppColors.amber),
                    label: Text(
                      l10n.common_retry,
                      style: AppTextStyles.titleSmall
                          .copyWith(color: AppColors.amber),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionStep() {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.register_provider_description_title, style: AppTextStyles.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.register_provider_description_subtitle,
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xxxl),
          SfTextField(
            controller: _descriptionController,
            hint: l10n.register_provider_description_hint,
            maxLines: 3,
          ),
          const SizedBox(height: AppSpacing.lg),
          SfTextField(
            controller: _bioController,
            hint: l10n.register_provider_bio_hint,
            maxLines: 5,
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep() {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.register_provider_review_title, style: AppTextStyles.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.register_provider_review_subtitle,
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xxxl),
          _buildReviewItem(
              Icons.person_outline, l10n.register_provider_review_name, _nameController.text),
          if (_phoneController.text.isNotEmpty)
            _buildReviewItem(
                Icons.phone_outlined, l10n.register_provider_review_phone, _phoneController.text),
          if (_specialtyController.text.isNotEmpty)
            _buildReviewItem(
                Icons.work_outline, l10n.register_provider_review_specialty, _specialtyController.text),
          _buildReviewItem(
            Icons.category_outlined,
            l10n.register_provider_review_category,
            _selectedCategoryId != null ? l10n.register_provider_review_category_selected : l10n.common_not_selected,
          ),
          _buildReviewItem(
            Icons.location_on_outlined,
            l10n.register_provider_review_location,
            _latitude != null && _locationCoords != null
                ? _locationCoords!
                : l10n.common_not_set,
          ),
          if (_descriptionController.text.isNotEmpty)
            _buildReviewItem(Icons.description_outlined, l10n.register_provider_review_description,
                _descriptionController.text),
          if (_bioController.text.isNotEmpty)
            _buildReviewItem(
                Icons.info_outline, l10n.register_provider_review_bio, _bioController.text),
        ],
      ),
    );
  }

  Widget _buildReviewItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.amber, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.labelMedium),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: AppTextStyles.bodyLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
