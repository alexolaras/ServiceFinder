import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/failure_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/sf_card.dart';
import '../../../../core/widgets/sf_gradient_button.dart';
import '../../../../core/widgets/sf_text_field.dart';
import '../../domain/entities/my_provider_entity.dart';
import '../../domain/entities/replace_services_params.dart';
import '../../domain/usecases/replace_my_services_usecase.dart';

class _ServiceDraft {
  String name;
  double basePrice;
  _ServiceDraft({required this.name, required this.basePrice});
}

abstract class _ServicesState {}

class _ServicesInitial extends _ServicesState {}

class _ServicesLoading extends _ServicesState {}

class _ServicesSuccess extends _ServicesState {
  final MyProviderEntity provider;
  _ServicesSuccess(this.provider);
}

class _ServicesError extends _ServicesState {
  final Failure failure;
  _ServicesError(this.failure);
}

class _ManageServicesCubit extends Cubit<_ServicesState> {
  final ReplaceMyServicesUseCase _useCase;

  _ManageServicesCubit(this._useCase) : super(_ServicesInitial());

  Future<void> save(List<_ServiceDraft> drafts) async {
    emit(_ServicesLoading());
    final params = ReplaceServicesParams(
      services: drafts
          .map((d) => ServiceInput(name: d.name, basePrice: d.basePrice))
          .toList(),
    );
    final result = await _useCase(params);
    result.fold(
      (failure) => emit(_ServicesError(failure)),
      (provider) => emit(_ServicesSuccess(provider)),
    );
  }
}

class ManageServicesPage extends StatefulWidget {
  final MyProviderEntity provider;

  const ManageServicesPage({super.key, required this.provider});

  @override
  State<ManageServicesPage> createState() => _ManageServicesPageState();
}

class _ManageServicesPageState extends State<ManageServicesPage> {
  late final List<_ServiceDraft> _drafts;
  late final _ManageServicesCubit _cubit;

  @override
  void initState() {
    super.initState();
    _drafts = widget.provider.services
        .map((s) => _ServiceDraft(name: s.name, basePrice: s.basePrice))
        .toList();
    _cubit = _ManageServicesCubit(sl<ReplaceMyServicesUseCase>());
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _openEditor({_ServiceDraft? existing, int? index}) async {
    final result = await showModalBottomSheet<_ServiceDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ServiceEditorSheet(initial: existing),
    );
    if (result == null) return;
    setState(() {
      if (index != null) {
        _drafts[index] = result;
      } else {
        _drafts.add(result);
      }
    });
  }

  void _remove(int index) {
    setState(() => _drafts.removeAt(index));
  }

  void _save() => _cubit.save(_drafts);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<_ManageServicesCubit, _ServicesState>(
        listener: (context, state) {
          if (state is _ServicesSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.manage_services_updated),
                backgroundColor: AppColors.emerald,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
            context.pop(true);
          } else if (state is _ServicesError) {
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
                      Text(l10n.manage_services_title,
                          style: AppTextStyles.headlineSmall),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxl),
                    itemCount: _drafts.length + 1,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, i) {
                      if (i == _drafts.length) {
                        return Padding(
                          padding:
                              const EdgeInsets.only(top: AppSpacing.md),
                          child: OutlinedButton.icon(
                            onPressed: () => _openEditor(),
                            icon: const Icon(Icons.add),
                            label: Text(l10n.manage_services_add),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.navy,
                              minimumSize:
                                  const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              side: BorderSide(
                                  color: AppColors.border, width: 1),
                            ),
                          ),
                        );
                      }
                      final draft = _drafts[i];
                      return SfCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(draft.name,
                                      style: AppTextStyles.titleMedium),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${draft.basePrice.toStringAsFixed(2)}',
                                    style: AppTextStyles.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined,
                                  color: AppColors.navy),
                              onPressed: () =>
                                  _openEditor(existing: draft, index: i),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: AppColors.coral),
                              onPressed: () => _remove(i),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: AppSpacing.xxl,
                    right: AppSpacing.xxl,
                    top: AppSpacing.lg,
                    bottom: MediaQuery.of(context).padding.bottom +
                        AppSpacing.lg,
                  ),
                  child: BlocBuilder<_ManageServicesCubit, _ServicesState>(
                    builder: (context, state) {
                      return SfGradientButton(
                        text: l10n.common_save_changes,
                        isLoading: state is _ServicesLoading,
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

class _ServiceEditorSheet extends StatefulWidget {
  final _ServiceDraft? initial;

  const _ServiceEditorSheet({this.initial});

  @override
  State<_ServiceEditorSheet> createState() => _ServiceEditorSheetState();
}

class _ServiceEditorSheetState extends State<_ServiceEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.initial?.name ?? '');
    _priceController = TextEditingController(
        text: widget.initial != null
            ? widget.initial!.basePrice.toString()
            : '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final draft = _ServiceDraft(
      name: _nameController.text.trim(),
      basePrice: double.parse(_priceController.text.trim()),
    );
    Navigator.of(context).pop(draft);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.initial == null
                    ? l10n.manage_services_add_title
                    : l10n.manage_services_edit_title,
                style: AppTextStyles.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.lg),
              SfTextField(
                controller: _nameController,
                hint: l10n.manage_services_name_hint,
                validator: (v) => v == null || v.trim().isEmpty
                    ? l10n.manage_services_name_required
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              SfTextField(
                controller: _priceController,
                hint: l10n.manage_services_price_hint,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return l10n.manage_services_price_required;
                  }
                  final parsed = double.tryParse(v.trim());
                  if (parsed == null || parsed < 0) {
                    return l10n.manage_services_price_invalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              SfGradientButton(
                text: l10n.common_done,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
