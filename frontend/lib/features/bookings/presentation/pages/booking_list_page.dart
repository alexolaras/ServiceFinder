import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/widgets/sf_empty_state.dart';
import '../../../../core/error/failure_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/booking_entity.dart';
import '../bloc/booking_bloc.dart';
import '../bloc/booking_event.dart';
import '../bloc/booking_state.dart';
import 'widgets/booking_card.dart';

class BookingListPage extends StatefulWidget {
  const BookingListPage({super.key});

  @override
  State<BookingListPage> createState() => _BookingListPageState();
}

class _BookingListPageState extends State<BookingListPage>
    with WidgetsBindingObserver {
  int _activeTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<BookingBloc>().add(const BookingsFetchRequested());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
    }
  }

  Future<void> _refresh() async {
    context.read<BookingBloc>().add(const BookingsFetchRequested());
  }

  List<BookingEntity> _filterBookings(List<BookingEntity> bookings) {
    return switch (_activeTab) {
      0 => bookings
          .where((b) =>
              b.status == BookingStatus.pending ||
              b.status == BookingStatus.confirmed ||
              b.status == BookingStatus.inProgress)
          .toList(),
      1 => bookings
          .where((b) => b.status == BookingStatus.completed)
          .toList(),
      2 => bookings
          .where((b) => b.status == BookingStatus.cancelled)
          .toList(),
      _ => bookings,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = [
      l10n.booking_tab_upcoming,
      l10n.booking_tab_past,
      l10n.booking_tab_cancelled,
    ];
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: RefreshIndicator(
        color: AppColors.amber,
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
          // ── Header ──
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + AppSpacing.lg,
                left: AppSpacing.xxl,
                right: AppSpacing.xxl,
                bottom: AppSpacing.xxl,
              ),
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(AppRadius.xl),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.booking_my_bookings_title, style: AppTextStyles.headlineLarge),
                  const SizedBox(height: AppSpacing.lg),

                  // Tab switcher
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.offWhite,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Row(
                      children: List.generate(tabs.length, (i) {
                        final isActive = _activeTab == i;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _activeTab = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.white
                                    : Colors.transparent,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.full),
                                boxShadow: isActive
                                    ? AppShadows.subtle
                                    : null,
                              ),
                              child: Text(
                                tabs[i],
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isActive
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.lg)),

          // ── Booking List ──
          BlocConsumer<BookingBloc, BookingState>(
            listenWhen: (_, current) =>
                current is BookingCancelled || current is BookingError,
            listener: (context, state) {
              if (state is BookingCancelled) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.booking_cancelled_toast),
                    backgroundColor: AppColors.emerald,
                  ),
                );
                context
                    .read<BookingBloc>()
                    .add(const BookingsFetchRequested());
              } else if (state is BookingError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.failure.localizedMessage(l10n)),
                    backgroundColor: AppColors.coral,
                  ),
                );
              }
            },
            buildWhen: (previous, current) =>
                current is BookingsLoaded ||
                current is BookingLoading ||
                current is BookingError,
            builder: (context, state) {
              if (state is BookingLoading) {
                return const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.amber),
                  ),
                );
              }
              if (state is BookingsLoaded) {
                final filtered = _filterBookings(state.bookings);
                if (filtered.isEmpty) {
                  return SliverFillRemaining(
                    child: _BookingsEmptyState(
                      activeTab: _activeTab,
                      onBrowse: () => context.goNamed(RouteNames.home),
                    ),
                  );
                }
                return SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                  sliver: SliverList.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (context, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final booking = filtered[index];
                      return BookingCard(
                        booking: booking,
                        onCancel: () => context
                            .read<BookingBloc>()
                            .add(BookingCancelRequested(bookingId: booking.id)),
                        onViewDetails: () => context.pushNamed(
                          RouteNames.bookingDetail,
                          pathParameters: {'id': booking.id},
                          extra: booking,
                        ),
                        onRebook: () => context.pushNamed(
                          RouteNames.bookingForm,
                          queryParameters: {'providerId': booking.providerId},
                        ),
                      )
                          .animate()
                          .fadeIn(
                            delay: Duration(milliseconds: index * 80),
                            duration: 400.ms,
                          )
                          .slideY(
                            begin: 0.05,
                            delay: Duration(milliseconds: index * 80),
                            duration: 400.ms,
                          );
                    },
                  ),
                );
              }
              if (state is BookingError) {
                return SliverToBoxAdapter(
                  child: SfEmptyState(
                    icon: Icons.error_outline,
                    title: l10n.booking_load_error,
                    description: state.failure.localizedMessage(l10n),
                    actionText: l10n.common_retry,
                    onAction: () => context
                        .read<BookingBloc>()
                        .add(const BookingsFetchRequested()),
                  ),
                );
              }
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            },
          ),

          const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.xxxl)),
          ],
        ),
      ),
    );
  }
}

// ── Custom Empty State ────────────────────────────────────────────────────────

class _BookingsEmptyState extends StatelessWidget {
  final int activeTab;
  final VoidCallback onBrowse;

  const _BookingsEmptyState({required this.activeTab, required this.onBrowse});

  static const String _calendarSvg = '''
<svg viewBox="0 0 200 200" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="40" y="40" width="120" height="120" rx="12" stroke="#0F2A4A" stroke-width="3"/>
  <line x1="40" y1="70" x2="160" y2="70" stroke="#0F2A4A" stroke-width="3"/>
  <circle cx="70" cy="100" r="8" fill="#F5A623"/>
  <circle cx="100" cy="100" r="8" fill="#F5A623"/>
  <circle cx="130" cy="100" r="8" fill="#F5A623"/>
  <circle cx="70" cy="130" r="8" fill="#F5A623"/>
  <circle cx="100" cy="130" r="8" fill="#F5A623"/>
  <path d="M125 135 L135 125 M125 125 L135 135" stroke="#E8635A" stroke-width="3" stroke-linecap="round"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = activeTab == 0
        ? l10n.booking_empty_upcoming
        : activeTab == 1
            ? l10n.booking_empty_past
            : l10n.booking_empty_cancelled;
    final description = activeTab == 0
        ? l10n.booking_empty_upcoming_desc
        : activeTab == 1
            ? l10n.booking_empty_past_desc
            : l10n.booking_empty_cancelled_desc;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Opacity(
              opacity: 0.3,
              child: SvgPicture.string(
                _calendarSvg,
                width: 128,
                height: 128,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              title,
              style: AppTextStyles.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              description,
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (activeTab == 0) ...[
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: onBrowse,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.amber,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                  ),
                  child: Text(
                    l10n.booking_browse_services,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
