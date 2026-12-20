import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart';
import '../models/match_request_model.dart';

final firebaseServiceProvider = Provider((ref) => FirebaseService());

final authStateProvider = StateProvider<UserModel?>((ref) => null);

/// All requests (sent + received) for the signed-in user.
final myRequestsProvider = StreamProvider<List<MatchRequestModel>>((ref) {
  final uid = ref.watch(authStateProvider.select((u) => u?.uid));
  if (uid == null) return Stream.value(<MatchRequestModel>[]);
  return ref.watch(firebaseServiceProvider).getMyRequests(uid);
});
