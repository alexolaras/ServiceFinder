import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/widgets/sf_empty_state.dart';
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

class _BookingListPageState extends State<BookingListPage> {
  int _activeTab = 0;
  final _tabs = ['Upcoming', 'Past', 'Cancelled'];

  @override
  void initState() {
    super.initState();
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
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: CustomScrollView(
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
                  Text('My Bookings', style: AppTextStyles.headlineLarge),
                  const SizedBox(height: AppSpacing.lg),

                  // Tab switcher
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.offWhite,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Row(
                      children: List.generate(_tabs.length, (i) {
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
                                _tabs[i],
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
          BlocBuilder<BookingBloc, BookingState>(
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
                    child: SfEmptyState(
                      icon: Icons.calendar_today,
                      title: _activeTab == 0
                          ? 'No upcoming bookings'
                          : _activeTab == 1
                              ? 'No past bookings'
                              : 'No cancelled bookings',
                      description: _activeTab == 0
                          ? 'Book a service to get started'
                          : null,
                      actionText: _activeTab == 0 ? 'Browse Services' : null,
                      onAction: _activeTab == 0
                          ? () => context.goNamed(RouteNames.home)
                          : null,
                    ),
                  );
                }
                return SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                  sliver: SliverList.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      return BookingCard(booking: filtered[index])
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
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            },
          ),

          const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.xxxl)),
        ],
      ),
    );
  }
}
