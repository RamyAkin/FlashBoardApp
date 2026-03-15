import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import 'glass_helpers.dart';

class FlashBottomNav extends StatelessWidget {
  const FlashBottomNav({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final items = <_NavItem>[
      const _NavItem('Home', Icons.home, '/home'),
      const _NavItem('Modules', Icons.folder_open, '/modules'),
      const _NavItem('Chat', Icons.chat_bubble_outline, '/chat'),
      const _NavItem('Leaderboard', Icons.emoji_events_outlined, '/leaderboard'),
      const _NavItem('Profile', Icons.person_outline, '/profile'),
    ];

    final activePath = _activePath(location);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPadding > 0 ? bottomPadding : 12),
      child: FrostedGlass(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        tintColor: AppColors.surface.withValues(alpha: 0.9),
        borderColor: AppColors.accent.withValues(alpha: 0.25),
        child: SizedBox(
          height: 60,
          child: Row(
            children: items.map((item) {
              final isActive = activePath == item.path;
              return Expanded(
                child: InkWell(
                  onTap: () => context.go(item.path),
                  borderRadius: BorderRadius.circular(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item.icon,
                        size: 20,
                        color: isActive
                            ? AppColors.accent
                            : AppColors.textLight.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isActive
                              ? AppColors.accent
                              : AppColors.textLight.withValues(alpha: 0.4),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  String _activePath(String location) {
    if (location.startsWith('/chat')) return '/chat';
    if (location.startsWith('/leaderboard')) return '/leaderboard';
    if (location.startsWith('/profile')) return '/profile';
    if (location.startsWith('/modules')) return '/modules';
    if (location.startsWith('/flashcard')) return '/modules';
    return '/home';
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon, this.path);

  final String label;
  final IconData icon;
  final String path;
}
