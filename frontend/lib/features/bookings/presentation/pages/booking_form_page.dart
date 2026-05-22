import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/localization/date_formatter.dart';
import '../../../../core/widgets/sf_card.dart';
import '../../../../core/widgets/sf_gradient_button.dart';
import '../../../../core/widgets/sf_sticky_bottom_bar.dart';
import '../../../../core/widgets/sf_text_field.dart';
import '../../../../core/error/failure_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../providers/domain/entities/service_entity.dart';
import '../bloc/booking_bloc.dart';
import '../bloc/booking_event.dart';
import '../bloc/booking_state.dart';
import 'location_picker_page.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_event.dart';

class BookingFormPage extends StatefulWidget {
  final String providerId;
  final String? providerName;
  final double? providerRating;
  /// Availability map from the backend: day-of-week → list of time ranges (e.g. "09:00-12:00").
  final Map<String, List<String>> availability;
  /// Services offered by this provider.
  final List<ServiceEntity> services;

  const BookingFormPage({
    super.key,
    required this.providerId,
    this.providerName,
    this.providerRating,
    this.availability = const {},
    this.services = const [],
  });

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _pageController = PageController();
  int _currentStep = 0;

  int _selectedDateIndex = 0;
  int? _selectedTimeIndex;
  Set<String> _bookedSlots = {};

  int? _selectedServiceIndex;
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  LatLng? _pickedLocation;

  final _dates = List.generate(14, (i) => DateTime.now().add(Duration(days: i)));

  static const _dayNames = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];


  List<String> get _timeSlots => _expandToHourlySlots(
        widget.availability[_dayNames[_dates[_selectedDateIndex].weekday - 1]] ?? [],
      );


  static List<String> _expandToHourlySlots(List<String> ranges) {
    final slots = <String>[];
    for (final range in ranges) {
      final parts = range.split('-');
      if (parts.length != 2) continue;
      final startHour = int.tryParse(parts[0].trim().split(':')[0]);
      final endHour = int.tryParse(parts[1].trim().split(':')[0]);
      if (startHour == null || endHour == null || startHour >= endHour) continue;
      for (int h = startHour; h < endHour; h++) {
        slots.add('${h.toString().padLeft(2, '0')}:00');
      }
    }
    return slots;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<BookingBloc>().add(
              BookedSlotsFetchRequested(
                providerId: widget.providerId,
                date: _dates[_selectedDateIndex],
              ),
            );
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _nextStep() {
    final l10n = AppLocalizations.of(context);
    if (_currentStep == 0 && _selectedTimeIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.booking_form_select_time_slot)),
      );
      return;
    }
    if (_currentStep == 1) {
      final address = _addressController.text.trim();
      final hasPin = _pickedLocation != null;
      if (!hasPin && address.length < 5) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.booking_form_location_error),
          ),
        );
        return;
      }
      if (_selectedServiceIndex == null && widget.services.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.booking_form_select_service_error)),
        );
        return;
      }
    }
    if (_currentStep < 2) {
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _submit();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      context.pop();
    }
  }

  void _submit() {
    if (_selectedTimeIndex == null) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.booking_form_select_time_slot)),
      );
      return;
    }

    final date = _dates[_selectedDateIndex];
    final slots = _timeSlots;
    final selectedSlot = slots[_selectedTimeIndex!];
    final timeParts = selectedSlot.split(':');
    final scheduledAt = DateTime(
      date.year, date.month, date.day,
      int.parse(timeParts[0]), int.parse(timeParts[1]),
    );

    final selectedService = _selectedServiceIndex != null
        ? widget.services[_selectedServiceIndex!].name
        : null;
    final selectedPrice = _selectedServiceIndex != null
        ? widget.services[_selectedServiceIndex!].basePrice
        : null;
    final addressText = _addressController.text.trim();
    final address = addressText.isEmpty ? null : addressText;
    final notes = _notesController.text.trim().isEmpty
        ? null
        : _notesController.text.trim();

    context.read<BookingBloc>().add(
          BookingCreateRequested(
            providerId: widget.providerId,
            scheduledAt: scheduledAt,
            notes: notes,
            serviceType: selectedService,
            address: address,
            price: selectedPrice,
            timeSlot: selectedSlot,
            latitude: _pickedLocation?.latitude,
            longitude: _pickedLocation?.longitude,
          ),
        );
  }

  Future<void> _openLocationPicker() async {
    final result = await Navigator.of(context).push<LocationPickResult>(
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(
          initialPosition: _pickedLocation,
          initialAddress: _addressController.text.trim().isEmpty
              ? null
              : _addressController.text.trim(),
        ),
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      _pickedLocation = result.position;
      if (result.address != null && result.address!.isNotEmpty) {
        _addressController.text = result.address!;
      }
    });
  }

  void _clearPickedLocation() {
    setState(() => _pickedLocation = null);
  }

  void _onDateSelected(int index) {
    setState(() {
      _selectedDateIndex = index;
      _selectedTimeIndex = null;
      _bookedSlots = {};
    });
    context.read<BookingBloc>().add(
          BookedSlotsFetchRequested(
            providerId: widget.providerId,
            date: _dates[index],
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stepLabels = [
      l10n.booking_form_step_datetime,
      l10n.booking_form_step_details,
      l10n.booking_form_step_confirm,
    ];

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: BlocListener<BookingBloc, BookingState>(
        listener: (context, state) {
          if (state is BookedSlotsLoaded) {
            setState(() => _bookedSlots = state.bookedSlots.toSet());
          } else if (state is BookingCreated) {
            context.read<BookingBloc>().add(const BookingsFetchRequested());
            context.read<ProfileBloc>().add(const ProfileFetchRequested());
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.booking_confirmed_toast)),
            );
            context.pop();
          } else if (state is BookingError) {
            final validationMessages = state.validationErrors?.entries
                .expand((e) => e.value)
                .join('\n');
            final baseMessage = state.failure.localizedMessage(l10n);
            final displayMessage = validationMessages != null
                ? '$baseMessage\n$validationMessages'
                : baseMessage;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(displayMessage),
                backgroundColor: AppColors.coral,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }
        },
        child: Column(
          children: [
            // ── Header ──
            Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + AppSpacing.lg,
                left: AppSpacing.xxl,
                right: AppSpacing.xxl,
                bottom: AppSpacing.lg,
              ),
              color: AppColors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _prevStep,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AppColors.offWhite,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back,
                              size: 20, color: AppColors.navy),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.booking_form_book_service,
                                style: AppTextStyles.headlineSmall),
                            Text(widget.providerName ?? l10n.booking_form_provider_fallback,
                                style: AppTextStyles.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Progress bar
                  Row(
                    children: List.generate(3, (i) {
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                          decoration: BoxDecoration(
                            color: i <= _currentStep
                                ? AppColors.amber
                                : AppColors.shimmerBase,
                            borderRadius:
                                BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.booking_form_step_label(_currentStep + 1, stepLabels[_currentStep]),
                    style: AppTextStyles.labelMedium,
                  ),
                ],
              ),
            ),

            // ── Steps ──
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                ],
              ),
            ),

            // ── Bottom CTA ──
            SfStickyBottomBar(
              child: BlocBuilder<BookingBloc, BookingState>(
                builder: (context, state) {
                  return SfGradientButton(
                    text: _currentStep == 2 ? l10n.booking_form_confirm_booking : l10n.booking_form_continue,
                    isLoading: state is BookingLoading,
                    onPressed: _nextStep,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Step 1: Date & Time ──
  Widget _buildStep1() {
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.booking_form_select_date, style: AppTextStyles.headlineSmall),
          const SizedBox(height: AppSpacing.lg),

          // Date grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.1,
            ),
            itemCount: _dates.length,
            itemBuilder: (_, index) {
              final date = _dates[index];
              final isSelected = _selectedDateIndex == index;
              final isToday = index == 0;

              return GestureDetector(
                onTap: () => _onDateSelected(index),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.amber : AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: isToday && !isSelected
                        ? Border.all(color: AppColors.amber, width: 1.5)
                        : null,
                    boxShadow: AppShadows.subtle,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        LocalizedDateFormatter.weekday(l10n, date.weekday),
                        style: AppTextStyles.labelSmall.copyWith(
                          color: isSelected
                              ? AppColors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${date.day}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? AppColors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: AppSpacing.xxl),
          Text(l10n.booking_form_select_time, style: AppTextStyles.headlineSmall),
          const SizedBox(height: AppSpacing.lg),

          // Time grid — driven by provider availability for the selected day
          Builder(builder: (context) {
            final slots = _timeSlots;
            if (slots.isEmpty) {
              return Center(
                child: Text(
                  l10n.booking_form_no_availability,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              );
            }
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.5,
              ),
              itemCount: slots.length,
              itemBuilder: (_, index) {
                final isSelected = _selectedTimeIndex == index;
                final isBooked = _bookedSlots.contains(slots[index]);
                return GestureDetector(
                  onTap: isBooked
                      ? null
                      : () => setState(() => _selectedTimeIndex = index),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isBooked
                          ? AppColors.shimmerBase
                          : isSelected
                              ? AppColors.amber
                              : AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      boxShadow: isBooked ? null : AppShadows.subtle,
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          slots[index],
                          style: AppTextStyles.monoSmall.copyWith(
                            color: isBooked
                                ? AppColors.textSecondary
                                : isSelected
                                    ? AppColors.white
                                    : AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (isBooked)
                          Text(
                            l10n.booking_form_slot_booked,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  // ── Step 2: Details ──
  Widget _buildStep2() {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.booking_form_select_service, style: AppTextStyles.headlineSmall),
          const SizedBox(height: AppSpacing.lg),
          if (widget.services.isEmpty)
            Text(
              l10n.booking_form_no_services,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          else
            for (int i = 0; i < widget.services.length; i++) ...[
              GestureDetector(
                onTap: () => setState(() => _selectedServiceIndex = i),
                child: SfCard(
                  border: _selectedServiceIndex == i
                      ? Border.all(color: AppColors.amber, width: 2)
                      : null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(widget.services[i].name,
                            style: AppTextStyles.titleSmall),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        '\$${widget.services[i].basePrice.toStringAsFixed(2)}',
                        style: AppTextStyles.monoMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Text(l10n.booking_form_location, style: AppTextStyles.headlineSmall),
              Text(
                ' *',
                style: AppTextStyles.headlineSmall
                    .copyWith(color: AppColors.coral),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.booking_form_location_hint,
            style: AppTextStyles.labelSmall
                .copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          _LocationPickerTile(
            picked: _pickedLocation,
            onPick: _openLocationPicker,
            onClear: _clearPickedLocation,
          ),
          const SizedBox(height: AppSpacing.md),
          SfTextField(
            controller: _addressController,
            hint: l10n.booking_form_address_hint,
            prefixIcon:
                const Icon(Icons.location_on, color: AppColors.textSecondary),
            onChanged: (_) => setState(() {}),
          ),

          const SizedBox(height: AppSpacing.lg),
          Text(l10n.booking_form_notes_label, style: AppTextStyles.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          SfTextField(
            controller: _notesController,
            hint: l10n.booking_form_notes_hint,
            maxLines: 4,
          ),
        ],
      ),
    );
  }

  // ── Step 3: Confirm ──
  Widget _buildStep3() {
    final l10n = AppLocalizations.of(context);
    final selectedDate = _dates[_selectedDateIndex];
    final selectedTime = _selectedTimeIndex != null
        ? _timeSlots[_selectedTimeIndex!]
        : null;

    final providerName = widget.providerName ?? l10n.booking_form_provider_fallback;
    final providerRating = widget.providerRating ?? 4.8;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: SfCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.booking_form_summary, style: AppTextStyles.headlineSmall),
            const SizedBox(height: AppSpacing.lg),

            // ── Provider info ──
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(Icons.person_rounded,
                        color: AppColors.white, size: 24),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(providerName,
                            style: AppTextStyles.titleSmall),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                color: AppColors.amber, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              providerRating.toStringAsFixed(1),
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.lg),

            // Details
            _SummaryRow(
              icon: Icons.calendar_today,
              label: l10n.booking_form_summary_date,
              value: '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
            ),
            const SizedBox(height: AppSpacing.lg),
            _SummaryRow(
              icon: Icons.access_time,
              label: l10n.booking_form_summary_time,
              value: selectedTime ?? l10n.common_not_selected,
              isMono: true,
            ),
            const SizedBox(height: AppSpacing.lg),
            _SummaryRow(
              icon: Icons.build_rounded,
              label: l10n.booking_form_summary_service,
              value: _selectedServiceIndex != null
                  ? widget.services[_selectedServiceIndex!].name
                  : l10n.common_not_selected,
            ),
            if (_addressController.text.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              _SummaryRow(
                icon: Icons.location_on,
                label: l10n.booking_form_summary_address,
                value: _addressController.text,
              ),
            ],
            if (_pickedLocation != null) ...[
              const SizedBox(height: AppSpacing.lg),
              _SummaryRow(
                icon: Icons.pin_drop,
                label: l10n.booking_form_summary_pinned,
                value:
                    '${_pickedLocation!.latitude.toStringAsFixed(5)}, ${_pickedLocation!.longitude.toStringAsFixed(5)}',
                isMono: true,
              ),
            ],
            if (_notesController.text.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              _SummaryRow(
                icon: Icons.note,
                label: l10n.booking_form_summary_notes,
                value: _notesController.text,
              ),
            ],

            const SizedBox(height: AppSpacing.xxl),
            const Divider(),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.booking_form_estimated_price, style: AppTextStyles.titleMedium),
                Text(
                  _selectedServiceIndex != null
                      ? '\$${widget.services[_selectedServiceIndex!].basePrice.toStringAsFixed(2)}'
                      : '--',
                  style: AppTextStyles.monoLarge,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationPickerTile extends StatelessWidget {
  final LatLng? picked;
  final VoidCallback onPick;
  final VoidCallback onClear;

  const _LocationPickerTile({
    required this.picked,
    required this.onPick,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasPin = picked != null;
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: hasPin ? AppColors.amber : AppColors.border,
            width: hasPin ? 1.5 : 1,
          ),
          boxShadow: AppShadows.subtle,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: hasPin
                    ? AppColors.amber.withValues(alpha: 0.15)
                    : AppColors.offWhite,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(
                hasPin ? Icons.pin_drop : Icons.map_outlined,
                size: 20,
                color: hasPin ? AppColors.amber : AppColors.navy,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasPin ? l10n.location_picker_pinned_on_map : l10n.location_picker_pick_on_map,
                    style: AppTextStyles.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasPin
                        ? '${picked!.latitude.toStringAsFixed(5)}, ${picked!.longitude.toStringAsFixed(5)}'
                        : l10n.location_picker_tap_to_open,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (hasPin)
              IconButton(
                tooltip: l10n.location_picker_clear_pin,
                icon: const Icon(Icons.close, size: 18),
                color: AppColors.textSecondary,
                onPressed: onClear,
              )
            else
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isMono;

  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isMono = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.amber, size: 20),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.labelSmall),
              Text(
                value,
                style: isMono
                    ? AppTextStyles.monoSmall
                        .copyWith(color: AppColors.textPrimary)
                    : AppTextStyles.titleSmall,
                softWrap: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
