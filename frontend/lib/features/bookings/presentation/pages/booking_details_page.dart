import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/localization/date_formatter.dart';
import '../../../../core/utils/helpers/map_helper.dart';
import '../../../../core/widgets/sf_card.dart';
import '../../../../core/widgets/sf_status_badge.dart';
import '../../../../core/error/failure_localizer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../messages/domain/usecases/create_conversation_usecase.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/booking_entity.dart';
import '../bloc/booking_bloc.dart';
import '../bloc/booking_event.dart';
import '../bloc/booking_state.dart';
import '../bloc/booking_tracking_cubit.dart';
import '../bloc/booking_tracking_state.dart';

class BookingDetailsPage extends StatelessWidget {
  final String bookingId;
  final BookingEntity? initialBooking;

  const BookingDetailsPage({
    super.key,
    required this.bookingId,
    this.initialBooking,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BookingTrackingCubit>(),
      child: _BookingDetailsView(
        bookingId: bookingId,
        initialBooking: initialBooking,
      ),
    );
  }
}

class _BookingDetailsView extends StatefulWidget {
  final String bookingId;
  final BookingEntity? initialBooking;

  const _BookingDetailsView({
    required this.bookingId,
    this.initialBooking,
  });

  @override
  State<_BookingDetailsView> createState() => _BookingDetailsViewState();
}

class _BookingDetailsViewState extends State<_BookingDetailsView> {
  BookingTrackingStatus? _lastTrackingStatus;

  @override
  void initState() {
    super.initState();
    // Refresh authoritative booking list once on entry so the local copy
    // reflects any real-time state we missed while the page was closed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingBloc>().add(const BookingsFetchRequested());
      _maybeStartTracking(widget.initialBooking);
    });
  }

  void _maybeStartTracking(BookingEntity? booking) {
    if (booking == null) return;
    if (booking.status != BookingStatus.inProgress) return;
    final cubit = context.read<BookingTrackingCubit>();
    if (_lastTrackingStatus == BookingTrackingStatus.active) return;
    _lastTrackingStatus = BookingTrackingStatus.active;
    cubit.start(
      bookingId: booking.id,
      providerId: booking.providerId,
      destinationAddress: booking.address,
    );
  }

  void _maybeStopTracking(BookingEntity? booking) {
    if (booking == null) return;
    if (booking.status == BookingStatus.inProgress) return;
    if (_lastTrackingStatus == null) return;
    _lastTrackingStatus = null;
    context.read<BookingTrackingCubit>().stop();
  }

  BookingEntity? _resolveBooking(BookingState state) {
    if (state is BookingsLoaded) {
      for (final b in state.bookings) {
        if (b.id == widget.bookingId) return b;
      }
    }
    return widget.initialBooking;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: BlocConsumer<BookingBloc, BookingState>(
        listenWhen: (_, current) =>
            current is BookingsLoaded ||
            current is BookingCancelled ||
            current is BookingError,
        listener: (context, state) {
          final l10n = AppLocalizations.of(context);
          if (state is BookingCancelled) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.booking_cancelled_toast),
                backgroundColor: AppColors.emerald,
              ),
            );
            context.read<BookingBloc>().add(const BookingsFetchRequested());
          } else if (state is BookingError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.failure.localizedMessage(l10n)),
                backgroundColor: AppColors.coral,
              ),
            );
          } else if (state is BookingsLoaded) {
            final b = _resolveBooking(state);
            if (b?.status == BookingStatus.inProgress) {
              _maybeStartTracking(b);
            } else {
              _maybeStopTracking(b);
            }
          }
        },
        builder: (context, state) {
          final booking = _resolveBooking(state);
          if (booking == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.amber),
            );
          }
          return _DetailsScrollView(booking: booking);
        },
      ),
    );
  }
}

class _DetailsScrollView extends StatelessWidget {
  final BookingEntity booking;
  const _DetailsScrollView({required this.booking});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _Header(booking: booking)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl)
              .copyWith(top: AppSpacing.lg, bottom: AppSpacing.xxxl),
          sliver: SliverList(
            delegate: SliverChildListDelegate.fixed([
              if (booking.status == BookingStatus.inProgress) ...[
                _LiveTrackingCard(booking: booking),
                const SizedBox(height: AppSpacing.md),
              ],
              _ScheduleCard(booking: booking),
              const SizedBox(height: AppSpacing.md),
              _ServiceCard(booking: booking),
              const SizedBox(height: AppSpacing.md),
              if (booking.address != null) ...[
                _AddressCard(booking: booking),
                const SizedBox(height: AppSpacing.md),
              ],
              if (booking.notes != null && booking.notes!.isNotEmpty) ...[
                _NotesCard(notes: booking.notes!),
                const SizedBox(height: AppSpacing.md),
              ],
              _ContactCard(booking: booking),
              const SizedBox(height: AppSpacing.md),
              _TimelineCard(booking: booking),
              const SizedBox(height: AppSpacing.lg),
              _Actions(booking: booking),
            ]),
          ),
        ),
      ],
    );
  }
}

// ── Header ───────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final BookingEntity booking;
  const _Header({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + AppSpacing.lg,
        left: AppSpacing.xxl,
        right: AppSpacing.xxl,
        bottom: AppSpacing.xxl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadius.xl)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_rounded),
                color: AppColors.textPrimary,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(AppLocalizations.of(context).booking_details_title, style: AppTextStyles.headlineLarge),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              _ProviderAvatar(url: booking.providerAvatarUrl, name: booking.providerName),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.providerName, style: AppTextStyles.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      booking.serviceType ?? booking.categoryName,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SfStatusBadge(status: booking.status),
              Text(
                '#${booking.id.substring(0, 8).toUpperCase()}',
                style: AppTextStyles.monoSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProviderAvatar extends StatelessWidget {
  final String? url;
  final String name;
  const _ProviderAvatar({this.url, required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: ClipOval(
        child: url != null
            ? Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _AvatarFallback(name: name),
              )
            : _AvatarFallback(name: name),
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  final String name;
  const _AvatarFallback({required this.name});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.amber.withValues(alpha: 0.15),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: AppTextStyles.titleMedium.copyWith(color: AppColors.amber),
        ),
      ),
    );
  }
}

// ── Live tracking ────────────────────────────────────────────────────────────

class _LiveTrackingCard extends StatefulWidget {
  final BookingEntity booking;
  const _LiveTrackingCard({required this.booking});

  @override
  State<_LiveTrackingCard> createState() => _LiveTrackingCardState();
}

class _LiveTrackingCardState extends State<_LiveTrackingCard> {
  GoogleMapController? _mapController;
  Timer? _staleTimer;
  bool _initialFitDone = false;
  bool _userMovedCamera = false;

  @override
  void initState() {
    super.initState();
    _staleTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _staleTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  String _staleness(AppLocalizations l10n, DateTime? at) {
    if (at == null) return l10n.booking_details_waiting_provider;
    final secs = DateTime.now().difference(at).inSeconds;
    if (secs < 5) return l10n.booking_details_just_now;
    if (secs < 60) return l10n.booking_details_seconds_ago(secs);
    final mins = secs ~/ 60;
    if (mins < 60) return l10n.booking_details_minutes_ago(mins);
    return l10n.booking_details_hours_ago(mins ~/ 60);
  }

  String _formatEta(AppLocalizations l10n, int seconds) {
    if (seconds < 60) return l10n.booking_details_eta_seconds(seconds);
    final mins = (seconds / 60).round();
    if (mins < 60) return l10n.booking_details_eta_minutes(mins);
    final hours = mins ~/ 60;
    final remMins = mins % 60;
    return remMins == 0
        ? l10n.booking_details_eta_hours(hours)
        : l10n.booking_details_eta_hours_minutes(hours, remMins);
  }

  String _formatDistance(AppLocalizations l10n, int meters) {
    if (meters < 1000) return l10n.booking_details_distance_m(meters);
    final km = meters / 1000;
    return l10n.booking_details_distance_km(km.toStringAsFixed(km >= 10 ? 0 : 1));
  }

  Future<void> _fitBounds(BookingTrackingState state) async {
    final controller = _mapController;
    if (controller == null) return;
    final points = <LatLng>[
      if (state.providerLocation != null) state.providerLocation!,
      if (state.destination != null) state.destination!,
      ...state.routePoints,
    ];
    if (points.isEmpty) return;
    if (points.length == 1) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(points.first, 15),
      );
      return;
    }
    final bounds = MapHelper.boundsFor(points);
    if (bounds == null) return;
    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 60),
    );
  }

  void _onUserGesture() {
    if (_userMovedCamera) return;
    setState(() => _userMovedCamera = true);
  }

  Future<void> _recenter(BookingTrackingState state) async {
    await _fitBounds(state);
    if (!mounted) return;
    setState(() => _userMovedCamera = false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BookingTrackingCubit, BookingTrackingState>(
      listenWhen: (prev, curr) =>
          prev.providerLocation != curr.providerLocation ||
          prev.routePoints != curr.routePoints ||
          prev.destination != curr.destination,
      listener: (context, state) async {
        if (_mapController == null) return;
        if (!_initialFitDone &&
            (state.destination != null || state.routePoints.isNotEmpty)) {
          _initialFitDone = true;
          await _fitBounds(state);
        } else if (!_userMovedCamera &&
            state.providerLocation != null &&
            state.destination == null) {
          await _mapController!.animateCamera(
            CameraUpdate.newLatLng(state.providerLocation!),
          );
        }
      },
      builder: (context, state) {
        final l10n = AppLocalizations.of(context);
        final loc = state.providerLocation;
        final isStale = state.lastUpdated != null &&
            DateTime.now().difference(state.lastUpdated!).inSeconds > 60;

        return SfCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: isStale ? AppColors.coral : AppColors.emerald,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(l10n.booking_details_live_tracking, style: AppTextStyles.titleMedium),
                    const Spacer(),
                    Text(
                      _staleness(l10n, state.lastUpdated),
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              if (state.etaSeconds != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm,
                  ),
                  child: _EtaBadge(
                    eta: _formatEta(l10n, state.etaSeconds!),
                    distance: state.distanceMeters != null
                        ? _formatDistance(l10n, state.distanceMeters!)
                        : null,
                  ),
                )
              else if (widget.booking.address == null ||
                  widget.booking.address!.trim().isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.booking_details_no_address_for_route,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(
                height: 240,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(AppRadius.lg),
                  ),
                  child: loc == null
                      ? Container(
                          color: AppColors.offWhite,
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CircularProgressIndicator(
                                color: AppColors.amber,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                state.status == BookingTrackingStatus.error
                                    ? l10n.booking_details_tracking_unavailable
                                    : l10n.booking_details_waiting_first_update,
                                style: AppTextStyles.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : Stack(
                          children: [
                            Listener(
                              onPointerDown: (_) => _onUserGesture(),
                              child: GoogleMap(
                                initialCameraPosition: CameraPosition(
                                  target: loc,
                                  zoom: 15,
                                ),
                                markers: {
                                  Marker(
                                    markerId: const MarkerId('provider'),
                                    position: loc,
                                    icon: BitmapDescriptor.defaultMarkerWithHue(
                                      BitmapDescriptor.hueOrange,
                                    ),
                                    infoWindow: InfoWindow(
                                      title: widget.booking.providerName,
                                    ),
                                  ),
                                  if (state.destination != null)
                                    Marker(
                                      markerId: const MarkerId('destination'),
                                      position: state.destination!,
                                      icon: BitmapDescriptor.defaultMarkerWithHue(
                                        BitmapDescriptor.hueAzure,
                                      ),
                                      infoWindow: InfoWindow(
                                        title: l10n.booking_details_destination,
                                        snippet: widget.booking.address,
                                      ),
                                    ),
                                },
                                polylines: state.routePoints.isEmpty
                                    ? const {}
                                    : {
                                        Polyline(
                                          polylineId: const PolylineId('route'),
                                          points: state.routePoints,
                                          color: AppColors.amber,
                                          width: 5,
                                          startCap: Cap.roundCap,
                                          endCap: Cap.roundCap,
                                          jointType: JointType.round,
                                        ),
                                      },
                                myLocationEnabled: true,
                                myLocationButtonEnabled: false,
                                zoomControlsEnabled: true,
                                zoomGesturesEnabled: true,
                                scrollGesturesEnabled: true,
                                tiltGesturesEnabled: true,
                                rotateGesturesEnabled: true,
                                compassEnabled: true,
                                gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                                  Factory<OneSequenceGestureRecognizer>(
                                    () => EagerGestureRecognizer(),
                                  ),
                                },
                                onMapCreated: (c) {
                                  _mapController = c;
                                  if (state.destination != null ||
                                      state.routePoints.isNotEmpty) {
                                    _initialFitDone = true;
                                    _fitBounds(state);
                                  }
                                },
                              ),
                            ),
                            if (_userMovedCamera)
                              Positioned(
                                top: AppSpacing.sm,
                                right: AppSpacing.sm,
                                child: _RecenterButton(
                                  onPressed: () => _recenter(state),
                                ),
                              ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EtaBadge extends StatelessWidget {
  final String eta;
  final String? distance;
  const _EtaBadge({required this.eta, this.distance});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 16, color: AppColors.amber),
          const SizedBox(width: AppSpacing.sm),
          Text(
            l10n.booking_details_arriving_in(eta),
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (distance != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: AppColors.textSecondary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              distance!,
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RecenterButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _RecenterButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      elevation: 3,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: const Padding(
          padding: EdgeInsets.all(AppSpacing.sm),
          child: Icon(
            Icons.my_location_rounded,
            size: 20,
            color: AppColors.navy,
          ),
        ),
      ),
    );
  }
}

// ── Schedule ─────────────────────────────────────────────────────────────────

class _ScheduleCard extends StatelessWidget {
  final BookingEntity booking;
  const _ScheduleCard({required this.booking});

  String? _countdown(AppLocalizations l10n) {
    if (booking.status != BookingStatus.confirmed &&
        booking.status != BookingStatus.pending) {
      return null;
    }
    final diff = booking.scheduledAt.difference(DateTime.now());
    if (diff.isNegative) return null;
    if (diff.inDays > 0) {
      return l10n.booking_details_countdown_days(diff.inDays, diff.inHours % 24);
    }
    if (diff.inHours > 0) {
      return l10n.booking_details_countdown_hours(diff.inHours, diff.inMinutes % 60);
    }
    return l10n.booking_details_countdown_minutes(diff.inMinutes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cd = _countdown(l10n);
    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.booking_details_schedule, style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.md),
          _IconRow(
            icon: Icons.calendar_today_rounded,
            label: LocalizedDateFormatter.fullDate(l10n, booking.scheduledAt),
          ),
          const SizedBox(height: AppSpacing.sm),
          _IconRow(
            icon: Icons.access_time_rounded,
            label: booking.timeSlot ??
                '${booking.scheduledAt.hour.toString().padLeft(2, '0')}'
                    ':${booking.scheduledAt.minute.toString().padLeft(2, '0')}',
            mono: true,
          ),
          if (cd != null) ...[
            const SizedBox(height: AppSpacing.sm),
            _IconRow(icon: Icons.hourglass_top_rounded, label: cd),
          ],
        ],
      ),
    );
  }
}

// ── Service / price ──────────────────────────────────────────────────────────

class _ServiceCard extends StatelessWidget {
  final BookingEntity booking;
  const _ServiceCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.booking_details_service, style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.md),
          _IconRow(
            icon: Icons.handyman_outlined,
            label: booking.serviceType ?? booking.categoryName,
          ),
          if (booking.price != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Text(
                  l10n.booking_details_total,
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.textSecondary),
                ),
                const Spacer(),
                Text(
                  '\$${booking.price!.toStringAsFixed(0)}',
                  style: AppTextStyles.monoLarge,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ── Address ──────────────────────────────────────────────────────────────────

class _AddressCard extends StatelessWidget {
  final BookingEntity booking;
  const _AddressCard({required this.booking});

  Future<void> _openInMaps() async {
    final query = Uri.encodeComponent(booking.address ?? '');
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.booking_details_address, style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.md),
          _IconRow(icon: Icons.location_on_rounded, label: booking.address!),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: _openInMaps,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.navy,
              side: BorderSide(color: AppColors.navy.withValues(alpha: 0.4)),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.map_rounded, size: 16),
            label: Text(l10n.booking_details_open_in_maps),
          ),
        ],
      ),
    );
  }
}

// ── Notes ────────────────────────────────────────────────────────────────────

class _NotesCard extends StatelessWidget {
  final String notes;
  const _NotesCard({required this.notes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.booking_details_notes, style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(notes, style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}

// ── Contact ──────────────────────────────────────────────────────────────────

class _ContactCard extends StatelessWidget {
  final BookingEntity booking;
  const _ContactCard({required this.booking});

  Future<void> _openChat(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      final result = await sl<CreateConversationUseCase>()(
        CreateConversationParams(providerId: booking.providerId),
      );
      result.fold(
        (failure) {
          messenger.showSnackBar(SnackBar(
            content: Text(failure.localizedMessage(l10n)),
            backgroundColor: AppColors.coral,
          ));
        },
        (conversation) {
          router.pushNamed(
            RouteNames.chat,
            pathParameters: {'conversationId': conversation.id},
            extra: conversation,
          );
        },
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.booking_details_open_chat_failed(e.toString())),
        backgroundColor: AppColors.coral,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isClosed = booking.status == BookingStatus.completed ||
        booking.status == BookingStatus.cancelled;

    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.booking_details_contact, style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isClosed ? null : () => _openChat(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    side: BorderSide(color: AppColors.navy.withValues(alpha: 0.4)),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
                  label: Text(l10n.booking_details_message),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Timeline ─────────────────────────────────────────────────────────────────

class _TimelineCard extends StatelessWidget {
  final BookingEntity booking;
  const _TimelineCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = <_TimelineStep>[
      _TimelineStep(
        label: l10n.booking_details_timeline_created,
        timestamp: booking.createdAt,
        done: true,
      ),
      _TimelineStep(
        label: l10n.booking_details_timeline_confirmed,
        timestamp: null,
        done: booking.status == BookingStatus.confirmed ||
            booking.status == BookingStatus.inProgress ||
            booking.status == BookingStatus.completed,
      ),
      _TimelineStep(
        label: l10n.booking_details_timeline_in_progress,
        timestamp: null,
        done: booking.status == BookingStatus.inProgress ||
            booking.status == BookingStatus.completed,
      ),
      _TimelineStep(
        label: booking.status == BookingStatus.cancelled
            ? l10n.booking_details_timeline_cancelled
            : l10n.booking_details_timeline_completed,
        timestamp: null,
        done: booking.status == BookingStatus.completed ||
            booking.status == BookingStatus.cancelled,
        isCancel: booking.status == BookingStatus.cancelled,
      ),
    ];

    return SfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.booking_details_status, style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < steps.length; i++)
            _TimelineRow(
              step: steps[i],
              isLast: i == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _TimelineStep {
  final String label;
  final DateTime? timestamp;
  final bool done;
  final bool isCancel;
  _TimelineStep({
    required this.label,
    required this.timestamp,
    required this.done,
    this.isCancel = false,
  });
}

class _TimelineRow extends StatelessWidget {
  final _TimelineStep step;
  final bool isLast;

  const _TimelineRow({required this.step, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final dotColor = step.isCancel && step.done
        ? AppColors.coral
        : step.done
            ? AppColors.emerald
            : AppColors.border;
    final textColor = step.done ? AppColors.textPrimary : AppColors.textSecondary;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.label, style: AppTextStyles.bodyMedium.copyWith(color: textColor)),
                  if (step.timestamp != null)
                    Text(
                      _formatTimestamp(step.timestamp!),
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textSecondary),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime dt) {
    final local = dt.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}'
        '-${local.day.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}'
        ':${local.minute.toString().padLeft(2, '0')}';
  }
}

// ── Actions ──────────────────────────────────────────────────────────────────

class _Actions extends StatelessWidget {
  final BookingEntity booking;
  const _Actions({required this.booking});

  Future<void> _confirmCancel(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.booking_cancel_dialog_title),
        content: Text(l10n.booking_cancel_dialog_customer_msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.common_keep),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.coral),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.booking_cancel_dialog_cancel_action),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<BookingBloc>().add(BookingCancelRequested(bookingId: booking.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canCancel = booking.status == BookingStatus.pending ||
        booking.status == BookingStatus.confirmed;
    final canRebook = booking.status == BookingStatus.completed ||
        booking.status == BookingStatus.cancelled;

    if (!canCancel && !canRebook) return const SizedBox.shrink();

    return SizedBox(
      width: double.infinity,
      child: canCancel
          ? OutlinedButton.icon(
              onPressed: () => _confirmCancel(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.coral,
                side: const BorderSide(color: AppColors.coral, width: 1.5),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.close_rounded, size: 16),
              label: Text(
                l10n.booking_details_cancel,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : ElevatedButton.icon(
              onPressed: () => context.pushNamed(
                RouteNames.bookingForm,
                queryParameters: {'providerId': booking.providerId},
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.amber,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.replay_rounded, size: 16),
              label: Text(
                l10n.booking_details_rebook,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
    );
  }
}

// ── Shared rows ──────────────────────────────────────────────────────────────

class _IconRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool mono;

  const _IconRow({required this.icon, required this.label, this.mono = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.amber),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            style: mono
                ? AppTextStyles.monoSmall.copyWith(color: AppColors.textPrimary)
                : AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}
