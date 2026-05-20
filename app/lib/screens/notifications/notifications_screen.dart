import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/socket_service.dart';
import '../profile/my_claims_screen.dart';
import '../home/home_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<dynamic> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    SocketService.instance.onNotification((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    try {
      final response = await NotificationService.getNotifications();
      if (response['status'] == 'success') {
        setState(() => _notifications = response['data'] ?? []);
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'MATCH_FOUND': return Icons.auto_awesome;
      case 'CLAIM_RECEIVED': return Icons.verified;
      case 'CLAIM_APPROVED': return Icons.check_circle;
      case 'CLAIM_REJECTED': return Icons.cancel;
      case 'MESSAGE': return Icons.mail;
      default: return Icons.notifications;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'MATCH_FOUND': return AppColors.primary;
      case 'CLAIM_RECEIVED': return AppColors.matchedYellow;
      case 'CLAIM_APPROVED': return AppColors.foundTeal;
      case 'CLAIM_REJECTED': return Colors.red;
      case 'MESSAGE': return AppColors.primary;
      default: return AppColors.textSecondary;
    }
  }

  void _onNotificationTap(dynamic n) async {
    final type = n['type'] ?? '';
    final data = n['data'] as Map<String, dynamic>? ?? {};

    // Mark as read
    if (n['read'] != true && n['id'] != null) {
      await NotificationService.markAsRead(n['id']);
      _load();
    }

    if (!mounted) return;

    switch (type) {
      case 'CLAIM_RECEIVED':
      case 'CLAIM_APPROVED':
      case 'CLAIM_REJECTED':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const MyClaimsScreen()));
        break;
      case 'MATCH_FOUND':
        final itemId = data['itemId'];
        if (itemId != null) Navigator.pushNamed(context, '/item-detail', arguments: itemId);
        break;
      case 'MESSAGE':
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen(initialTab: 3)),
          (route) => false,
        );
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text('Notifications', style: AppTextStyles.h3),
        actions: [
          TextButton(
            onPressed: () async {
              await NotificationService.markAllRead();
              _load();
            },
            child: Text('Mark all read', style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _notifications.isEmpty
                ? Center(child: Text('No notifications yet', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)))
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: _notifications.length,
                      itemBuilder: (context, index) {
                        final n = _notifications[index];
                        final type = n['type'] ?? '';
                        final read = n['read'] ?? false;
                        return GestureDetector(
                          onTap: () => _onNotificationTap(n),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: read ? AppColors.white : AppColors.primaryLight.withValues(alpha: 0.3),
                              borderRadius: AppRadius.cardRadius,
                              boxShadow: const [AppShadows.card],
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40, height: 40,
                                  decoration: BoxDecoration(color: _colorForType(type).withValues(alpha: 0.15), shape: BoxShape.circle),
                                  child: Icon(_iconForType(type), color: _colorForType(type), size: 20),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(n['title'] ?? '', style: AppTextStyles.labelMedium),
                                      const SizedBox(height: 4),
                                      Text(n['body'] ?? '', style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                                if (!read)
                                  Container(
                                    width: 8, height: 8,
                                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
      ),
    );
  }
}
