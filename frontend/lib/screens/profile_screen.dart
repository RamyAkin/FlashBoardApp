import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_colors.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/glass_helpers.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    return Scaffold(
      body: FutureBuilder<String>(
        future: _loadName(),
        builder: (context, snapshot) {
          final name = snapshot.data ?? 'Student';
          final initial = name.isNotEmpty ? name[0].toUpperCase() : 'S';

          return Column(
            children: [
              Stack(
                children: [
                  Container(
                    height: 220,
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: -20,
                          right: -40,
                          child: Container(
                            width: 160,
                            height: 160,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.accent.withValues(alpha: 0.12),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accent.withValues(alpha: 0.2),
                                  blurRadius: 60,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -30,
                          left: -40,
                          child: Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.accent.withValues(alpha: 0.1),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accent.withValues(alpha: 0.2),
                                  blurRadius: 60,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.background.withValues(alpha: 0.0),
                                  AppColors.background.withValues(alpha: 0.6),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 16,
                    child: SafeArea(
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: AppColors.textLight),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        glassWrap(
                          shape: liquidCircle(),
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [AppColors.accent, AppColors.cardBg],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accent.withValues(alpha: 0.5),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              initial,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 36,
                                    color: AppColors.textLight,
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          name,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 22,
                              ),
                        ),
                        Text(
                          'FlashBoard Member',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontSize: 13,
                                color: AppColors.textLight.withValues(alpha: 0.6),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Transform.translate(
                  offset: const Offset(0, -28),
                  child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.textLight,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _statCell(
                              context,
                              icon: Icons.gps_fixed,
                              value: '142',
                              label: 'Cards Studied',
                            ),
                            _statCell(
                              context,
                              icon: Icons.tune,
                              value: '4',
                              label: 'Modules',
                            ),
                            _statCell(
                              context,
                              icon: Icons.local_fire_department,
                              value: '7',
                              label: 'Day Streak',
                            ),
                          ],
                        ),
                        Divider(
                          color: AppColors.background.withValues(alpha: 0.1),
                          height: 32,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.background.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.background.withValues(alpha: 0.1),
                            ),
                          ),
                          child: Column(
                            children: [
                              _settingsRow(
                                context,
                                icon: Icons.calendar_today_outlined,
                                label: 'Exam Date',
                              ),
                              Divider(
                                indent: 56,
                                height: 1,
                                color: AppColors.background.withValues(alpha: 0.1),
                              ),
                              _settingsRow(
                                context,
                                icon: Icons.track_changes_outlined,
                                label: 'Daily Card Limit',
                              ),
                              Divider(
                                indent: 56,
                                height: 1,
                                color: AppColors.background.withValues(alpha: 0.1),
                              ),
                              _settingsRow(
                                context,
                                icon: Icons.notifications_none,
                                label: 'Notification Preferences',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => _signOut(context),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.3),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Sign Out',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                    color: AppColors.accent,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: FlashBottomNav(location: location),
    );
  }

  Widget _statCell(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.accent, size: 24),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: AppColors.background,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: AppColors.background.withValues(alpha: 0.5),
              ),
        ),
      ],
    );
  }

  Widget _settingsRow(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.accent, size: 20),
      ),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: AppColors.background,
            ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: AppColors.background.withValues(alpha: 0.4),
      ),
    );
  }

  Future<String> _loadName() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('flashboard_user_name');
    if (name == null || name.trim().isEmpty) return 'Student';
    return name.trim();
  }

  Future<void> _signOut(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('flashboard_user_name');
    if (!context.mounted) return;
    context.go('/');
  }
}
