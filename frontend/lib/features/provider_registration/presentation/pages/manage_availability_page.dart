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
import '../../domain/entities/my_provider_entity.dart';
import '../../domain/entities/replace_availability_params.dart';
import '../../domain/usecases/replace_my_availability_usecase.dart';

const _daysOfWeek = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

abstract class _AvailabilityState {}

class _AvailabilityInitial extends _AvailabilityState {}

class _AvailabilityLoading extends _AvailabilityState {}

class _AvailabilitySuccess extends _AvailabilityState {
  final MyProviderEntity provider;
  _AvailabilitySuccess(this.provider);
}

class _AvailabilityError extends _AvailabilityState {
  final Failure failure;
  _AvailabilityError(this.failure);
}

class _ManageAvailabilityCubit extends Cubit<_AvailabilityState> {
  final ReplaceMyAvailabilityUseCase _useCase;

  _ManageAvailabilityCubit(this._useCase) : super(_AvailabilityInitial());

  Future<void> save(Map<String, List<String>> schedule) async {
    emit(_AvailabilityLoading());
    final trimmed = <String, List<String>>{
      for (final entry in schedule.entries)
        if (entry.value.isNotEmpty) entry.key: List<String>.from(entry.value),
    };
    final result =
        await _useCase(ReplaceAvailabilityParams(availability: trimmed));
    result.fold(
      (failure) => emit(_AvailabilityError(failure)),
      (provider) => emit(_AvailabilitySuccess(provider)),
    );
  }
}

class ManageAvailabilityPage extends StatefulWidget {
  final MyProviderEntity provider;

  const ManageAvailabilityPage({super.key, required this.provider});

  @override
  State<ManageAvailabilityPage> createState() =>
      _ManageAvailabilityPageState();
}

class _ManageAvailabilityPageState extends State<ManageAvailabilityPage> {
  late final Map<String, List<String>> _draft;
  late final _ManageAvailabilityCubit _cubit;

  @override
  void initState() {
    super.initState();
    _draft = {
      for (final day in _daysOfWeek)
        day: List<String>.from(widget.provider.availability[day] ?? const []),
    };
    _cubit = _ManageAvailabilityCubit(sl<ReplaceMyAvailabilityUseCase>());
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  int _toMinutes(String hhmm) {
    final parts = hhmm.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  ({int start, int end})? _parseSlot(String slot) {
    final parts = slot.split('-');
    if (parts.length != 2) return null;
    return (start: _toMinutes(parts[0]), end: _toMinutes(parts[1]));
  }

  bool _overlapsExisting(String day, int start, int end) {
    for (final existing in _draft[day]!) {
      final parsed = _parseSlot(existing);
      if (parsed == null) continue;
      if (start < parsed.end && parsed.start < end) return true;
    }
    return false;
  }

  String _format(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _addSlot(String day) async {
    final l10n = AppLocalizations.of(context);
    final start = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      helpText: l10n.manage_availability_start_time,
    );
    if (start == null || !mounted) return;
    final end = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: (start.hour + 1) % 24, minute: start.minute),
      helpText: l10n.manage_availability_end_time,
    );
    if (end == null || !mounted) return;

    final startMin = start.hour * 60 + start.minute;
    final endMin = end.hour * 60 + end.minute;

    if (endMin <= startMin) {
      _showError(l10n.manage_availability_end_after_start);
      return;
    }
    if (_overlapsExisting(day, startMin, endMin)) {
      _showError(
        l10n.manage_availability_slot_overlap(_localizedDay(l10n, day)),
      );
      return;
    }

    setState(() {
      _draft[day]!.add('${_format(start)}-${_format(end)}');
      _draft[day]!.sort((a, b) => _toMinutes(a.split('-')[0])
          .compareTo(_toMinutes(b.split('-')[0])));
    });
  }

  void _removeSlot(String day, int index) {
    setState(() => _draft[day]!.removeAt(index));
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.coral,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _save() => _cubit.save(_draft);

  String _localizedDay(AppLocalizations l10n, String day) {
    switch (day) {
      case 'Monday':
        return l10n.weekday_monday;
      case 'Tuesday':
        return l10n.weekday_tuesday;
      case 'Wednesday':
        return l10n.weekday_wednesday;
      case 'Thursday':
        return l10n.weekday_thursday;
      case 'Friday':
        return l10n.weekday_friday;
      case 'Saturday':
        return l10n.weekday_saturday;
      case 'Sunday':
        return l10n.weekday_sunday;
      default:
        return day;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<_ManageAvailabilityCubit, _AvailabilityState>(
        listener: (context, state) {
          if (state is _AvailabilitySuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.manage_availability_updated),
                backgroundColor: AppColors.emerald,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
            context.pop(true);
          } else if (state is _AvailabilityError) {
            _showError(state.failure.localizedMessage(l10n));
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
                      Text(l10n.manage_availability_title,
                          style: AppTextStyles.headlineSmall),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxl),
                    itemCount: _daysOfWeek.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, i) {
                      final day = _daysOfWeek[i];
                      final slots = _draft[day]!;
                      return SfCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_localizedDay(l10n, day),
                                style: AppTextStyles.titleMedium),
                            const SizedBox(height: AppSpacing.sm),
                            if (slots.isEmpty)
                              Text(l10n.manage_availability_no_slots,
                                  style: AppTextStyles.bodySmall),
                            if (slots.isNotEmpty)
                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                children: [
                                  for (var j = 0; j < slots.length; j++)
                                    Chip(
                                      label: Text(slots[j]),
                                      backgroundColor: AppColors.offWhite,
                                      side: BorderSide(
                                          color: AppColors.border),
                                      deleteIcon: const Icon(Icons.close,
                                          size: 16),
                                      onDeleted: () => _removeSlot(day, j),
                                    ),
                                ],
                              ),
                            const SizedBox(height: AppSpacing.md),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: () => _addSlot(day),
                                icon: const Icon(Icons.add, size: 18),
                                label: Text(l10n.manage_availability_add_slot),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.navy,
                                ),
                              ),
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
                  child: BlocBuilder<_ManageAvailabilityCubit,
                      _AvailabilityState>(
                    builder: (context, state) {
                      return SfGradientButton(
                        text: l10n.common_save_changes,
                        isLoading: state is _AvailabilityLoading,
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
