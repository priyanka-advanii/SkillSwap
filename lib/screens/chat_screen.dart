import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_message_model.dart';
import '../models/match_request_model.dart';
import '../providers/auth_provider.dart';
import '../services/firebase_service.dart';
import '../widgets/common.dart';

/// Opens the chat for an accepted request (same room for both people).
void openChat(BuildContext context, MatchRequestModel req, String myUid) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChatScreen(
        chatId: FirebaseService.chatIdFor(req.senderId, req.receiverId),
        otherName: req.otherName(myUid),
        intro: req.message,
        introFrom: req.senderName,
      ),
    ),
  );
}

Future<void> acceptAndOpenChat(
  BuildContext context,
  WidgetRef ref,
  MatchRequestModel req,
  String myUid,
) async {
  try {
    await ref.read(firebaseServiceProvider).updateRequestStatus(req.id, 'accepted');
    if (context.mounted) openChat(context, req, myUid);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not accept: $e')),
      );
    }
  }
}

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  final String otherName;
  final String intro;
  final String introFrom;
  const ChatScreen({
    required this.chatId,
    this.otherName = 'Skill Peer',
    this.intro = '',
    this.introFrom = '',
    super.key,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();
    try {
      await ref.read(firebaseServiceProvider).sendMessage(widget.chatId, text);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Message not sent: $e')),
        );
      }
    }
  }

  Widget _introCard() {
    final from = widget.introFrom.isEmpty ? 'First message' : '${widget.introFrom} wrote';
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.orange.withAlpha(34),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.orange.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.waving_hand_rounded, size: 16, color: AppColors.orange),
              const SizedBox(width: 6),
              Text(
                '$from with the request:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: darken(AppColors.orange),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(widget.intro, style: const TextStyle(color: AppColors.ink, height: 1.35)),
        ],
      ),
    );
  }

  Widget _bubble(ChatMessageModel m, bool isMe) {
    final time = TimeOfDay.fromDateTime(m.timestamp).format(context);
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(
          gradient: isMe ? AppColors.bubble : null,
          color: isMe ? null : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(14),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              m.text,
              style: TextStyle(
                color: isMe ? Colors.white : AppColors.ink,
                fontSize: 15,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: TextStyle(
                fontSize: 10.5,
                color: isMe ? Colors.white70 : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(firebaseServiceProvider);
    final myId = service.currentUser?.uid ?? '';
    final hasIntro = widget.intro.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.header),
        ),
        title: Row(
          children: [
            UserAvatar(name: widget.otherName, radius: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.otherName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessageModel>>(
              stream: service.getMessages(widget.chatId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Could not load messages: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data!;
                if (messages.isEmpty && !hasIntro) {
                  return const EmptyState(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'Say hello! 👋',
                    subtitle: 'Plan when and where to swap your skills.',
                  );
                }
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(14),
                  itemCount: messages.length + (hasIntro ? 1 : 0),
                  itemBuilder: (context, idx) {
                    if (idx == messages.length) return _introCard();
                    final m = messages[idx];
                    return _bubble(m, m.senderId == myId);
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      onSubmitted: (_) => _send(),
                      textInputAction: TextInputAction.send,
                      decoration: InputDecoration(
                        hintText: 'Plan a time and place to swap...',
                        filled: true,
                        fillColor: AppColors.bg,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(26),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.bubble,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white),
                      onPressed: _send,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
