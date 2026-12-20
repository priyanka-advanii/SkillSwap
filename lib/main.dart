import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'firebase_options.dart'; 
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    const ProviderScope(
      child: SkillSwapApp(),
    ),
  );

  // Seed in the background so a failure can't block the UI
  seedMockUsers().catchError((e) => debugPrint('Seeding failed: $e'));
}
Future<void> seedMockUsers() async {
  final db = FirebaseFirestore.instance;
  
  // Hyderabad coordinates to guarantee matches local to your network area
  double testLat = 25.3960; 
  double testLng = 68.3578;

  List<Map<String, dynamic>> mockUsers = [
    {
      'uid': 'mock_user_alpha',
      'name': 'Sarah Jenkins (Peer)',
      'bio': 'UI/UX Designer specializing in Figma wireframes.',
      'skillsToTeach': ['UI Design', 'Figma', 'Graphics'],
      'skillsToLearn': ['Flutter', 'Dart'],
      'latitude': testLat + 0.01, 
      'longitude': testLng + 0.01,
      'rating': 4.9,
    },
    {
      'uid': 'mock_user_beta',
      'name': 'David Miller (Senior)',
      'bio': 'Mobile developer looking to pick up photography skills.',
      'skillsToTeach': ['Flutter', 'Firebase', 'State Management'],
      'skillsToLearn': ['Photography', 'Guitar'],
      'latitude': testLat - 0.015,
      'longitude': testLng + 0.012,
      'rating': 5.0,
    },
    {
      'uid': 'mock_user_gamma',
      'name': 'Aisha Khan',
      'bio': 'Guitarist looking to build a portfolio website.',
      'skillsToTeach': ['Guitar', 'Music Theory'],
      'skillsToLearn': ['UI Design', 'HTML'],
      'latitude': testLat + 0.005,
      'longitude': testLng - 0.02,
      'rating': 4.8,
    }
  ];

  for (var user in mockUsers) {
    await db.collection('users').doc(user['uid']).set(user);
  }
}

class SkillSwapApp extends StatelessWidget {
  const SkillSwapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkillSwap Engine',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
      ),
      home: const LoginScreen(),
    );
  }
}