import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/match_request_model.dart';
import '../providers/auth_provider.dart';
import '../widgets/common.dart';
import 'chats_screen.dart';
import 'discover_tab.dart';
import 'profile_screen.dart';
import 'requests_screen.dart';

/// Main screen with bottom navigation: Discover, Requests, Connections, Profile.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(authStateProvider);
    final requests = ref.watch(myRequestsProvider).valueOrNull ?? <MatchRequestModel>[];
    final pendingIn = me == null
        ? 0
        : requests.where((r) => r.receiverId == me.uid && r.status == 'pending').length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: IndexedStack(
        index: _index,
        children: const [
          DiscoverTab(),
          RequestsTab(),
          ChatsTab(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.purple.withAlpha(40),
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded, color: AppColors.purple),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingIn > 0,
              label: Text('$pendingIn'),
              child: const Icon(Icons.inbox_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingIn > 0,
              label: Text('$pendingIn'),
              child: const Icon(Icons.inbox_rounded, color: AppColors.purple),
            ),
            label: 'Requests',
          ),
          const NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum_rounded, color: AppColors.purple),
            label: 'Connections',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.purple),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
