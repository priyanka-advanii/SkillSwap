import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/match_request_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/match_provider.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

class DiscoverTab extends ConsumerWidget {
  const DiscoverTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(recommendedMatchesProvider);
    final me = ref.watch(authStateProvider);
    final requests = ref.watch(myRequestsProvider).valueOrNull ?? <MatchRequestModel>[];
    if (me == null) return const SizedBox.shrink();

    final firstName = me.name.trim().isEmpty ? 'there' : me.name.trim().split(' ').first;
    final count = matchesAsync.valueOrNull?.length ?? 0;

    return Column(
      children: [
        GradientHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, $firstName 👋',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                count == 0
                    ? 'Looking for skill buddies near you...'
                    : '$count ${count == 1 ? 'match' : 'matches'} within 50 km',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
        Expanded(
          child: matchesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Could not load matches: $err')),
            data: (matches) {
              if (matches.isEmpty) {
                return const EmptyState(
                  icon: Icons.near_me_outlined,
                  title: 'No matches nearby yet',
                  subtitle:
                      'Add more skills in your Profile, or check back soon. We look within 50 km.',
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                itemCount: matches.length,
                itemBuilder: (context, index) {
                  final UserModel user = matches[index]['user'];
                  final double distance = matches[index]['distance'];
                  return _MatchCard(
                    user: user,
                    distance: distance,
                    me: me,
                    requests: requests,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MatchCard extends ConsumerWidget {
  final UserModel user;
  final double distance;
  final UserModel me;
  final List<MatchRequestModel> requests;
  const _MatchCard({
    required this.user,
    required this.distance,
    required this.me,
    required this.requests,
  });

  MatchRequestModel? _existing() {
    for (final r in requests) {
      if (r.involves(user.uid) && r.involves(me.uid) && r.status != 'declined') {
        return r;
      }
    }
    return null;
  }

  Future<void> _sendRequest(BuildContext context, WidgetRef ref) async {
    final theirTeach = user.skillsToTeach.where((s) => skillIn(me.skillsToLearn, s)).toList();
    final myTeach = me.skillsToTeach.where((s) => skillIn(user.skillsToLearn, s)).toList();

    final first = user.name.trim().isEmpty ? 'there' : user.name.trim().split(' ').first;
    var draft = 'Hi $first! ';
    if (theirTeach.isNotEmpty) draft += 'I would love to learn ${theirTeach.join(', ')} from you. ';
    if (myTeach.isNotEmpty) draft += 'In return I can teach ${myTeach.join(', ')}. ';
    draft += 'Want to swap?';

    final ctrl = TextEditingController(text: draft);
    final message = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Say hi to ${user.name}'),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: fieldDecoration('Your quick message', Icons.chat_bubble_outline_rounded),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.purple),
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Send request'),
          ),
        ],
      ),
    );
    if (message == null) return;

    try {
      await ref.read(firebaseServiceProvider).sendMatchRequest(
            receiverId: user.uid,
            senderName: me.name,
            receiverName: user.name,
            message: message,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.purple,
            content: Text('Request sent to ${user.name}! 🎉'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not send request: $e')),
        );
      }
    }
  }

  Widget _action(BuildContext context, WidgetRef ref) {
    final existing = _existing();
    final purple = FilledButton.styleFrom(
      backgroundColor: AppColors.purple,
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );

    if (existing == null) {
      return FilledButton.icon(
        style: purple,
        onPressed: () => _sendRequest(context, ref),
        icon: const Icon(Icons.waving_hand_rounded, size: 18),
        label: const Text('Connect & say hi', style: TextStyle(fontWeight: FontWeight.bold)),
      );
    }
    if (existing.status == 'accepted') {
      return FilledButton.icon(
        style: purple.copyWith(backgroundColor: const WidgetStatePropertyAll(AppColors.teal)),
        onPressed: () => openChat(context, existing, me.uid),
        icon: const Icon(Icons.chat_bubble_rounded, size: 18),
        label: const Text('Message', style: TextStyle(fontWeight: FontWeight.bold)),
      );
    }
    if (existing.senderId == me.uid) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: null,
        icon: const Icon(Icons.schedule_rounded, size: 18),
        label: const Text('Request sent, waiting for reply'),
      );
    }
    // They sent me a request that is still pending.
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: AppColors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () =>
                ref.read(firebaseServiceProvider).updateRequestStatus(existing.id, 'declined'),
            child: const Text('Decline'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: FilledButton.icon(
            style: purple,
            onPressed: () => acceptAndOpenChat(context, ref, existing, me.uid),
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Accept & chat', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withAlpha(25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 6,
            decoration: const BoxDecoration(
              gradient: AppColors.header,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    UserAvatar(name: user.name, radius: 26),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, size: 16, color: AppColors.orange),
                              const SizedBox(width: 3),
                              Text(
                                user.rating.toStringAsFixed(1),
                                style: TextStyle(color: Colors.grey[700], fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.teal.withAlpha(34),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.location_on_rounded, size: 14, color: darken(AppColors.teal)),
                          const SizedBox(width: 3),
                          Text(
                            '${distance.toStringAsFixed(1)} km',
                            style: TextStyle(
                              color: darken(AppColors.teal),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (user.bio.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(user.bio, style: TextStyle(color: Colors.grey[700], height: 1.35)),
                ],
                if (user.skillsToTeach.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const SectionLabel(
                    text: 'CAN TEACH',
                    icon: Icons.school_rounded,
                    color: AppColors.green,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: user.skillsToTeach
                        .map((s) => SkillChip(
                              label: s,
                              color: AppColors.green,
                              highlight: skillIn(me.skillsToLearn, s),
                            ))
                        .toList(),
                  ),
                ],
                if (user.skillsToLearn.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const SectionLabel(
                    text: 'WANTS TO LEARN',
                    icon: Icons.lightbulb_rounded,
                    color: AppColors.orange,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: user.skillsToLearn
                        .map((s) => SkillChip(
                              label: s,
                              color: AppColors.orange,
                              highlight: skillIn(me.skillsToTeach, s),
                            ))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 18),
                _action(context, ref),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
