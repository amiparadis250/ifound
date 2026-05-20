import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/services/claim_service.dart';
import '../../core/services/api_service.dart';
import '../inbox/chat_detail_screen.dart';

class MyClaimsScreen extends StatefulWidget {
  const MyClaimsScreen({super.key});

  @override
  State<MyClaimsScreen> createState() => _MyClaimsScreenState();
}

class _MyClaimsScreenState extends State<MyClaimsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _myClaims = [];
  List<dynamic> _receivedClaims = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final myRes = await ClaimService.getMyClaims();
      final receivedRes = await ApiService.get('/claims/received', auth: true);
      if (myRes['status'] == 'success') _myClaims = myRes['data'] ?? [];
      if (receivedRes['status'] == 'success') _receivedClaims = receivedRes['data'] ?? [];
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _respondClaim(String id, String status) async {
    final response = await ClaimService.respondToClaim(id, status);
    if (mounted) {
      if (response['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(status == 'APPROVED' ? 'Claim approved!' : 'Claim rejected'),
          backgroundColor: status == 'APPROVED' ? AppColors.foundTeal : Colors.red,
        ));
        _load();
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text('My Claims', style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [Tab(text: 'Claims I Made'), Tab(text: 'Claims Received')],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildClaimsList(_myClaims, isMine: true),
                _buildClaimsList(_receivedClaims, isMine: false),
              ],
            ),
    );
  }

  Widget _buildClaimsList(List<dynamic> claims, {required bool isMine}) {
    if (claims.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.verified_outlined, size: 48, color: AppColors.textSecondary),
        const SizedBox(height: AppSpacing.sm),
        Text('No claims yet', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
      ]));
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: claims.length,
        itemBuilder: (context, index) => _buildClaimCard(claims[index], isMine: isMine),
      ),
    );
  }

  Widget _buildClaimCard(dynamic claim, {required bool isMine}) {
    final item = claim['item'] ?? {};
    final status = claim['status'] ?? 'PENDING';
    final statusColor = status == 'APPROVED' ? Colors.green : status == 'REJECTED' ? Colors.red : AppColors.matchedYellow;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Item info
          Row(
            children: [
              if ((item['photos'] as List?)?.isNotEmpty == true)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(item['photos'][0], width: 44, height: 44, fit: BoxFit.cover, errorBuilder: (c, e, s) => _placeholder()),
                )
              else
                _placeholder(),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['name'] ?? 'Unknown Item', style: AppTextStyles.labelMedium),
                    const SizedBox(height: 2),
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(color: item['type'] == 'LOST' ? AppColors.primary : AppColors.foundTeal, borderRadius: AppRadius.chipRadius),
                        child: Text(item['type'] ?? '', style: AppTextStyles.chipText.copyWith(color: AppColors.white, fontSize: 8)),
                      ),
                    ]),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: AppRadius.chipRadius),
                child: Text(status, style: AppTextStyles.chipText.copyWith(color: statusColor, fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Claimant info (for received claims)
          if (!isMine && claim['claimant'] != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Claimant:', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  if ((claim['claimant']['name'] ?? '').isNotEmpty)
                    Row(children: [
                      const Icon(Icons.person, size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(claim['claimant']['name'], style: AppTextStyles.bodySmall),
                    ]),
                  if ((claim['claimant']['email'] ?? '').isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.email_outlined, size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(claim['claimant']['email'], style: AppTextStyles.bodySmall),
                    ]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Last location
          if ((claim['lastLocation'] ?? '').isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.foundTealBg, borderRadius: BorderRadius.circular(8)),
              child: Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: AppColors.foundTeal),
                  const SizedBox(width: 6),
                  Expanded(child: Text(claim['lastLocation'], style: AppTextStyles.bodySmall)),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Hidden detail
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Verification detail:', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(claim['hiddenDetail'] ?? '', style: AppTextStyles.bodySmall),
              ],
            ),
          ),

          // Actions for received claims
          if (!isMine && status == 'PENDING') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: OutlinedButton(
                      onPressed: () => _respondClaim(claim['id'], 'REJECTED'),
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                      child: const Text('Reject', style: TextStyle(color: Colors.red, fontSize: 12)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: ElevatedButton(
                      onPressed: () => _respondClaim(claim['id'], 'APPROVED'),
                      child: const Text('Approve', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Message button for received claims
          if (!isMine && claim['claimant'] != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 36,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => ChatDetailScreen(
                      name: claim['claimant']['name'] ?? 'Claimant',
                      avatarUrl: claim['claimant']['avatar'] ?? '',
                      partnerId: claim['claimant']['id'] ?? claim['claimantId'] ?? '',
                    ),
                  ));
                },
                icon: const Icon(Icons.chat_bubble_outline, size: 16),
                label: const Text('Message Claimant', style: TextStyle(fontSize: 12)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _placeholder() => Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.image, size: 18, color: AppColors.textSecondary));
}
