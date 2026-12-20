import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/match_request_model.dart';
import '../providers/auth_provider.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

class RequestsTab extends ConsumerWidget {
  const RequestsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authStateProvider);
    final async = ref.watch(myRequestsProvider);
    if (me == null) return const SizedBox.shrink();

    if (async.hasError) {
      return Center(child: Text('Could not load requests: ${async.error}'));
    }

    final all = async.valueOrNull ?? <MatchRequestModel>[];
    final incoming =
        all.where((r) => r.receiverId == me.uid && r.status == 'pending').toList();
    final sent = all.where((r) => r.senderId == me.uid).toList();

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          GradientHeader(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Requests',
                  style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'People who want to swap skills with you',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 10),
                TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  indicatorColor: Colors.white,
                  dividerColor: Colors.transparent,
                  tabs: [
                    Tab(text: 'Incoming (${incoming.length})'),
                    Tab(text: 'Sent (${sent.length})'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                incoming.isEmpty
                    ? const EmptyState(
                        icon: Icons.inbox_rounded,
                        title: 'No new requests',
                        subtitle: 'When someone wants to swap skills with you, it shows up here.',
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: incoming
                            .map((r) => _IncomingCard(req: r, myUid: me.uid))
                            .toList(),
                      ),
                sent.isEmpty
                    ? const EmptyState(
                        icon: Icons.send_rounded,
                        title: 'Nothing sent yet',
                        subtitle: 'Go to Discover and tap "Connect & say hi" on a match.',
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: sent
                            .map((r) => _SentCard(req: r, myUid: me.uid))
                            .toList(),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String text;
  const _MessageBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '"$text"',
        style: const TextStyle(color: AppColors.ink, fontStyle: FontStyle.italic, height: 1.35),
      ),
    );
  }
}

class _IncomingCard extends ConsumerWidget {
  final MatchRequestModel req;
  final String myUid;
  const _IncomingCard({required this.req, required this.myUid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(name: req.senderName, radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      req.senderName.isEmpty ? 'Skill Peer' : req.senderName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'wants to swap skills with you',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (req.message.trim().isNotEmpty) _MessageBubble(text: req.message),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => ref
                      .read(firebaseServiceProvider)
                      .updateRequestStatus(req.id, 'declined'),
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.purple,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => acceptAndOpenChat(context, ref, req, myUid),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Accept & chat', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SentCard extends StatelessWidget {
  final MatchRequestModel req;
  final String myUid;
  const _SentCard({required this.req, required this.myUid});

  @override
  Widget build(BuildContext context) {
    final name = req.otherName(myUid);
    final Color color;
    final String label;
    switch (req.status) {
      case 'accepted':
        color = AppColors.green;
        label = 'Accepted';
        break;
      case 'declined':
        color = AppColors.red;
        label = 'Declined';
        break;
      default:
        color = AppColors.orange;
        label = 'Pending';
    }

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(name: name, radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'To $name',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'Skill swap request',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
              StatusPill(text: label, color: color),
            ],
          ),
          if (req.message.trim().isNotEmpty) _MessageBubble(text: req.message),
          if (req.status == 'accepted') ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () => openChat(context, req, myUid),
              icon: const Icon(Icons.chat_bubble_rounded, size: 18),
              label: const Text('Open chat', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }
}
