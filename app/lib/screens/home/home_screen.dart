import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_shadows.dart';
import 'home_feed.dart';
import '../inbox/inbox_screen.dart';
import '../profile/profile_screen.dart';
import '../report/report_lost_step1.dart';
import '../report/report_found_step1.dart';
import '../map/map_view_screen.dart';
import '../search/search_screen.dart';

class HomeScreen extends StatefulWidget {
  final int initialTab;
  const HomeScreen({super.key, this.initialTab = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _navIndex;

  @override
  void initState() {
    super.initState();
    _navIndex = widget.initialTab;
  }

  Widget _buildScreen() {
    switch (_navIndex) {
      case 0:
        return HomeFeed(onSwitchTab: (i) => setState(() => _navIndex = i));
      case 1:
        return const SearchScreen();
      case 2:
        return const MapViewScreen();
      case 3:
        return const InboxScreen();
      case 4:
        return const ProfileScreen();
      default:
        return HomeFeed(onSwitchTab: (i) => setState(() => _navIndex = i));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _buildScreen()),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(border: AppShadows.bottomNav),
        child: BottomNavigationBar(
          currentIndex: _navIndex,
          onTap: (i) => setState(() => _navIndex = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'Search'),
            BottomNavigationBarItem(icon: Icon(Icons.map_outlined), label: 'Map'),
            BottomNavigationBarItem(icon: Icon(Icons.mail_rounded), label: 'Inbox'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
      floatingActionButton: _navIndex == 0
          ? Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [AppShadows.floatingBtn],
              ),
              child: FloatingActionButton(
                onPressed: () => _showReportSheet(context),
                backgroundColor: AppColors.primary,
                child: const Icon(Icons.add, color: AppColors.white),
              ),
            )
          : null,
    );
  }

  void _showReportSheet(BuildContext context) {    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Text('What would you like to report?', style: AppTextStyles.h2),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportLostStep1())); },
                  child: const Text('I Lost Something'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity, height: 52,
                child: OutlinedButton(
                  onPressed: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportFoundStep1())); },
                  child: const Text('I Found Something'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

