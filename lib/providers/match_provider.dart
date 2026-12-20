import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import '../models/user_model.dart';
import '../services/location_service.dart';

final locationServiceProvider = Provider((ref) => LocationService());

final recommendedMatchesProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final firebaseService = ref.watch(firebaseServiceProvider);
  final locationService = ref.watch(locationServiceProvider);
  final currentUser = ref.watch(authStateProvider);

  if (currentUser == null) return Stream.value([]);

  return firebaseService.getAllUsers().map((users) {
    List<Map<String, dynamic>> operationalMatches = [];

    for (var user in users) {
      if (user.uid == currentUser.uid) continue;

      // Symmetric intersection check: do my wants overlap their skills or vice-versa?
      bool isMatch = user.skillsToTeach.any((s) => skillIn(currentUser.skillsToLearn, s)) ||
                     user.skillsToLearn.any((s) => skillIn(currentUser.skillsToTeach, s));

      if (isMatch) {
        double distance = locationService.calculateDistance(
          currentUser.latitude,
          currentUser.longitude,
          user.latitude,
          user.longitude,
        );

        // Maximum location neighborhood threshold set to 50 Kilometers
        if (distance <= 50.0) {
          operationalMatches.add({'user': user, 'distance': distance});
        }
      }
    }
    operationalMatches.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));
    return operationalMatches;
  });
});