import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/match_provider.dart';
import '../models/user_model.dart';
import '../widgets/common.dart';
import 'home_screen.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _teachKey = GlobalKey<SkillEditorState>();
  final _learnKey = GlobalKey<SkillEditorState>();
  List<String> _teach = [];
  List<String> _learn = [];
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.red,
        content: Text(msg),
      ),
    );
  }

  Future<void> _saveProfile() async {
    _teachKey.currentState?.flushPending();
    _learnKey.currentState?.flushPending();

    if (_nameCtrl.text.trim().isEmpty) {
      _snack('Please enter your name');
      return;
    }
    if (_teach.isEmpty && _learn.isEmpty) {
      _snack('Add at least one skill to teach or learn');
      return;
    }

    setState(() => _isSaving = true);
    final authService = ref.read(firebaseServiceProvider);
    final locService = ref.read(locationServiceProvider);

    try {
      final position = await locService.getCurrentLocation();
      final userModel = UserModel(
        uid: authService.currentUser!.uid,
        name: _nameCtrl.text.trim(),
        bio: _bioCtrl.text.trim(),
        skillsToTeach: _teach,
        skillsToLearn: _learn,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      await authService.saveUserProfile(userModel);
      ref.read(authStateProvider.notifier).state = userModel;
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } catch (e) {
      _snack('Setup failed: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const GradientHeader(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.swap_horizontal_circle_rounded, color: Colors.white, size: 48),
                SizedBox(height: 12),
                Text(
                  'Tell us about yourself',
                  style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  'We use your skills and location to find people near you to swap with.',
                  style: TextStyle(color: Colors.white70, height: 1.35),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameCtrl,
                  decoration: fieldDecoration('Full name', Icons.person_outline_rounded),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _bioCtrl,
                  maxLines: 2,
                  decoration: fieldDecoration('Short bio', Icons.article_outlined),
                ),
                const SizedBox(height: 24),
                SkillEditor(
                  key: _teachKey,
                  label: 'SKILLS I CAN TEACH',
                  hint: 'e.g. Flutter, Chess',
                  icon: Icons.school_rounded,
                  color: AppColors.green,
                  skills: _teach,
                  onChanged: (v) => setState(() => _teach = v),
                ),
                const SizedBox(height: 22),
                SkillEditor(
                  key: _learnKey,
                  label: 'SKILLS I WANT TO LEARN',
                  hint: 'e.g. Guitar, Photography',
                  icon: Icons.lightbulb_rounded,
                  color: AppColors.orange,
                  skills: _learn,
                  onChanged: (v) => setState(() => _learn = v),
                ),
                const SizedBox(height: 30),
                _isSaving
                    ? const Center(child: CircularProgressIndicator())
                    : FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.purple,
                          minimumSize: const Size.fromHeight(54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: _saveProfile,
                        icon: const Icon(Icons.near_me_rounded),
                        label: const Text(
                          'Complete & find peers near me',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Your browser will ask for location permission. Please allow it.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
