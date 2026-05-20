import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/api_service.dart';
import 'edit_profile_screen.dart';
import 'my_items_screen.dart';
import 'my_claims_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  Map<String, dynamic>? _stats;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final userRes = await AuthService.getMe();
      final statsRes = await ApiService.get('/users/stats', auth: true);
      if (userRes['status'] == 'success') setState(() => _user = userRes['data']);
      if (statsRes['status'] == 'success') setState(() => _stats = statsRes['data']);
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) Navigator.pushReplacementNamed(context, '/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.lg),

          // Avatar
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen())).then((_) => _load()),
            child: Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.background,
                    backgroundImage: _user?['avatar'] != null ? NetworkImage(_user!['avatar']) : null,
                    child: _user?['avatar'] == null ? const Icon(Icons.person, size: 40, color: AppColors.textSecondary) : null,
                  ),
                  Positioned(
                    bottom: 2, right: 2,
                    child: Container(
                      width: 24, height: 24,
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.edit, size: 12, color: AppColors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          Text(_user?['name'] ?? 'User', style: AppTextStyles.h2),
          const SizedBox(height: 2),
          Text(_user?['email'] ?? '', style: AppTextStyles.bodySmall),
          if (_user?['bio'] != null) ...[
            const SizedBox(height: 4),
            Text(_user!['bio'], style: AppTextStyles.caption),
          ],
          const SizedBox(height: AppSpacing.lg),

          // Stats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Row(
              children: [
                _statBox('Reported', '${_stats?['reported'] ?? 0}'),
                const SizedBox(width: AppSpacing.sm),
                _statBox('Returned', '${_stats?['returned'] ?? 0}'),
                const SizedBox(width: AppSpacing.sm),
                _statBox('Claims', '${_stats?['claims'] ?? 0}'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Settings
          _settingsTile(Icons.person_outline, 'Edit Profile', onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen())).then((_) => _load());
          }),
          _settingsTile(Icons.inventory_2_outlined, 'My Items', onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const MyItemsScreen()));
          }),
          _settingsTile(Icons.verified_outlined, 'My Claims', onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const MyClaimsScreen()));
          }),
          _settingsTile(Icons.help_outline, 'Help & Support', onTap: () {}),
          const SizedBox(height: AppSpacing.md),

          // Logout
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: _logout,
                style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                child: const Text('Log Out', style: TextStyle(color: Colors.red)),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  Widget _statBox(String label, String count) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: AppRadius.inputRadius),
        child: Column(
          children: [
            Text(count, style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }

  Widget _settingsTile(IconData icon, String title, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(title, style: AppTextStyles.bodyMedium)),
            const Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
