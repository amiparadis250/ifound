import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import 'chat_detail_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: AppColors.textPrimary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: AppTextStyles.labelMedium,
          unselectedLabelStyle: AppTextStyles.labelMedium,
          indicatorColor: AppColors.primary,
          indicatorWeight: 2,
          tabs: const [
            Tab(text: 'Active Claims'),
            Tab(text: 'All Messages'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildActiveClaimChat(),
              _buildAllMessages(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActiveClaimChat() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              _systemBubble(
                color: AppColors.foundTeal,
                icon: Icons.check_circle,
                title: 'Claim Approved',
                body: 'Arrange pick-up for your MacBook Pro.',
              ),
              const SizedBox(height: AppSpacing.md),
              _itemCard(),
              const SizedBox(height: AppSpacing.md),
              _messageBubble('Hello! I found your laptop at the reception desk in Kigali Heights.', isMe: false),
              const SizedBox(height: AppSpacing.sm),
              _messageBubble('Thank you so much! I was so worried. Can I come pick it up tomorrow at 10 AM?', isMe: true),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 4, right: 4),
                  child: Text('Read 14:02', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _messageBubble('Yes, 10 AM works perfectly. Please bring your ID for verification.', isMe: false),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Text('Claim was verified by Admin', style: AppTextStyles.caption.copyWith(fontStyle: FontStyle.italic)),
              ),
              const SizedBox(height: AppSpacing.sm),
              _messageBubble("Perfect, I'll be there. I've", isMe: true),
            ],
          ),
        ),
        _inputBar(),
      ],
    );
  }

  Widget _buildAllMessages() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _conversationTile(
          name: 'Jean-Claude',
          message: 'About the lost Car Keys',
          time: '2h ago',
          avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=100&h=100&fit=crop&crop=face',
          unread: 2,
          isOnline: true,
        ),
        _conversationTile(
          name: 'Marie',
          message: 'MacBook Pro pick-up confirmed \u2705',
          time: '5h ago',
          avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100&h=100&fit=crop&crop=face',
          unread: 0,
          isOnline: true,
        ),
        _conversationTile(
          name: 'iFound Admin',
          message: 'Your claim has been verified successfully',
          time: '1d ago',
          avatarUrl: '',
          unread: 1,
          isOnline: false,
          isAdmin: true,
        ),
        _conversationTile(
          name: 'Patrick',
          message: 'Is this your wallet? I found it near...',
          time: '2d ago',
          avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=100&h=100&fit=crop&crop=face',
          unread: 0,
          isOnline: false,
        ),
        _conversationTile(
          name: 'Diane',
          message: 'Thank you so much for returning my phone!',
          time: '3d ago',
          avatarUrl: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=100&h=100&fit=crop&crop=face',
          unread: 0,
          isOnline: false,
        ),
      ],
    );
  }

  Widget _inputBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm + MediaQuery.of(context).padding.bottom),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.attach_file, color: AppColors.textSecondary, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(20)),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: AppTextStyles.bodySmall,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            child: const Icon(Icons.send, color: AppColors.white, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _systemBubble({required Color color, required IconData icon, required String title, required String body}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color, borderRadius: AppRadius.cardRadius),
      child: Row(
        children: [
          Icon(icon, color: AppColors.white, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelMedium.copyWith(color: AppColors.white)),
                Text(body, style: AppTextStyles.caption.copyWith(color: AppColors.white.withValues(alpha: 0.9))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemCard() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: AppRadius.cardRadius, border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=100&h=100&fit=crop',
              width: 44, height: 44, fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(width: 44, height: 44, color: AppColors.border),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MacBook Pro M2 (Space Grey)', style: AppTextStyles.labelMedium),
                Text('Found at Kigali Heights \u2022 Oct 24', style: AppTextStyles.caption),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 18, color: AppColors.textSecondary),
        ],
      ),
    );
  }

  Widget _messageBubble(String text, {required bool isMe}) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
        ),
        child: Text(text, style: AppTextStyles.bodyMedium.copyWith(color: isMe ? AppColors.white : AppColors.textPrimary)),
      ),
    );
  }

  Widget _conversationTile({
    required String name,
    required String message,
    required String time,
    required String avatarUrl,
    required int unread,
    required bool isOnline,
    bool isAdmin = false,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => ChatDetailScreen(name: name, avatarUrl: avatarUrl),
        ));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: unread > 0 ? AppColors.primaryLight.withValues(alpha: 0.3) : AppColors.white,
          borderRadius: AppRadius.cardRadius,
          border: Border.all(color: unread > 0 ? AppColors.primary.withValues(alpha: 0.2) : AppColors.border),
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: isAdmin ? AppColors.primary : AppColors.background,
                  backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                  child: avatarUrl.isEmpty
                      ? Icon(isAdmin ? Icons.shield_rounded : Icons.person, color: isAdmin ? AppColors.white : AppColors.textSecondary, size: 20)
                      : null,
                ),
                if (isOnline)
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      width: 12, height: 12,
                      decoration: BoxDecoration(color: AppColors.foundTeal, shape: BoxShape.circle, border: Border.all(color: AppColors.white, width: 2)),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(name, style: unread > 0 ? AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w700) : AppTextStyles.labelMedium)),
                      Text(time, style: AppTextStyles.caption.copyWith(color: unread > 0 ? AppColors.primary : AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(message, style: unread > 0 ? AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500) : AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      if (unread > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 20, height: 20,
                          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                          child: Center(child: Text('$unread', style: AppTextStyles.labelSmall.copyWith(color: AppColors.white, fontSize: 10))),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
