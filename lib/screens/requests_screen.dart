import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import 'chat_screen.dart';

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firebaseService = ref.watch(firebaseServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Exchange Requests')),
      body: StreamBuilder(
        stream: firebaseService.getIncomingRequests(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final requests = snapshot.data!;
          if (requests.isEmpty) return const Center(child: Text('No active handshake requests pending.'));

          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index];
              return ListTile(
                title: Text('Request from ${req.senderName}'),
                subtitle: const Text('Wants to exchange matching skills with you'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check_circle, color: Colors.green),
                      onPressed: () async {
                        await firebaseService.updateRequestStatus(req.id, 'accepted');
                        final mutualChatId = '${req.senderId}_${req.receiverId}';
                        if (context.mounted) {
                          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ChatScreen(chatId: mutualChatId)));
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.cancel, color: Colors.red),
                      onPressed: () async {
                        await firebaseService.updateRequestStatus(req.id, 'declined');
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}