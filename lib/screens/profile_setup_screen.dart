import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/match_provider.dart';
import '../models/user_model.dart';
import 'home_screen.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _teachCtrl = TextEditingController();
  final _learnCtrl = TextEditingController();
  bool _isSaving = false;

  void _saveProfile() async {
    setState(() => _isSaving = true);
    final authService = ref.read(firebaseServiceProvider);
    final locService = ref.read(locationServiceProvider);
    
    try {
      final position = await locService.getCurrentLocation();
      final userModel = UserModel(
        uid: authService.currentUser!.uid,
        name: _nameCtrl.text.trim(),
        bio: _bioCtrl.text.trim(),
        skillsToTeach: _teachCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
        skillsToLearn: _learnCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
        latitude: position.latitude,
        longitude: position.longitude,
      );

      await authService.saveUserProfile(userModel);
      ref.read(authStateProvider.notifier).state = userModel;
      if (mounted) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Setup Failed: ${e.toString()}')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Create Profile'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tell us about yourself', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('We use your skills and location to map out matching exchanges.', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 28),
            
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: 'Full Name', 
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                prefixIcon: const Icon(Icons.person_outline_rounded)
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bioCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Short Bio', 
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                prefixIcon: const Icon(Icons.article_outlined)
              ),
            ),
            const SizedBox(height: 24),
            
            const Row(
              children: [
                Icon(Icons.school_outlined, size: 18, color: Colors.deepPurple),
                SizedBox(width: 8),
                Text('Skills Matrix Configuration', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ],
            ),
            const Padding(padding: EdgeInsets.symmetric(vertical: 8.0), child: Divider()),
            
            TextField(
              controller: _teachCtrl,
              decoration: InputDecoration(
                labelText: 'Skills You Can Teach', 
                hintText: 'Flutter, Chess, UI Design',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                prefixIcon: const Icon(Icons.arrow_upward_rounded, color: Colors.green)
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _learnCtrl,
              decoration: InputDecoration(
                labelText: 'Skills You Want to Learn', 
                hintText: 'Python, Guitar, Photography',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                prefixIcon: const Icon(Icons.arrow_downward_rounded, color: Colors.blue)
              ),
            ),
            const SizedBox(height: 36),
            
            // Fixed the broken ElevatedButton structure here
            _isSaving 
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Text('Complete & Find Peers Near Me', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                )
          ],
        ),
      ),
    );
  }
}