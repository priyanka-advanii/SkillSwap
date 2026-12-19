import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart';

final firebaseServiceProvider = Provider((ref) => FirebaseService());

final authStateProvider = StateProvider<UserModel?>((ref) => null);