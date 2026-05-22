import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../di/injection_container.dart';
import '../../../features/map/services/provider_location_broadcast_service.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';

/// Shell scaffold with bottom navigation for the 5 main tabs.
class MainShell extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final ProviderLocationBroadcastService _locationBroadcaster;

  @override
  void initState() {
    super.initState();
    _locationBroadcaster = sl<ProviderLocationBroadcastService>();
    _locationBroadcaster.start();
  }

  @override
  void dispose() {
    _locationBroadcaster.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: _BottomNavBar(
        currentIndex: widget.navigationShell.currentIndex,
        onTap: (index) => widget.navigationShell.goBranch(
          index,
          initialLocation: index == widget.navigationShell.currentIndex,
        ),
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _BottomNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = <_NavItem>[
      _NavItem(icon: Icons.grid_view_rounded, label: l10n.nav_home),
      _NavItem(icon: Icons.map_outlined, label: l10n.nav_map),
      _NavItem(icon: Icons.chat_bubble_outline_rounded, label: l10n.nav_messages),
      _NavItem(icon: Icons.calendar_today_rounded, label: l10n.nav_bookings),
      _NavItem(icon: Icons.person_outline_rounded, label: l10n.nav_profile),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isActive = index == currentIndex;

              return GestureDetector(
                onTap: () => onTap(index),
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 64,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        color: isActive
                            ? AppColors.amber
                            : AppColors.textSecondary,
                        size: 24,
                      ),
                      const SizedBox(height: 2),
                      AnimatedScale(
                        scale: isActive ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.elasticOut,
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            color: AppColors.amber,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isActive ? FontWeight.w600 : FontWeight.w400,
                          color: isActive
                              ? AppColors.amber
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;

  const _NavItem({required this.icon, required this.label});
}
