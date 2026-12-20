import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/match_request_model.dart';
import '../providers/auth_provider.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

/// "Connections": everyone whose request was accepted, with a chat for each.
class ChatsTab extends ConsumerWidget {
  const ChatsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authStateProvider);
    final async = ref.watch(myRequestsProvider);
    if (me == null) return const SizedBox.shrink();

    final connections = (async.valueOrNull ?? <MatchRequestModel>[])
        .where((r) => r.status == 'accepted')
        .toList();

    return Column(
      children: [
        GradientHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Connections',
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                connections.isEmpty
                    ? 'Accepted swaps appear here'
                    : '${connections.length} ${connections.length == 1 ? 'person' : 'people'} to swap skills with',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        Expanded(
          child: connections.isEmpty
              ? const EmptyState(
                  icon: Icons.forum_outlined,
                  title: 'No connections yet',
                  subtitle:
                      'Once a request is accepted, you can message each other here to plan your swap.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: connections.length,
                  itemBuilder: (context, i) {
                    final r = connections[i];
                    final name = r.otherName(me.uid);
                    return InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => openChat(context, r, me.uid),
                      child: SoftCard(
                        child: Row(
                          children: [
                            UserAvatar(name: name, radius: 26),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    r.message.trim().isEmpty ? 'Tap to say hello 👋' : r.message,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chat_bubble_rounded, color: AppColors.teal),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
