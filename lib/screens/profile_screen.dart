import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/match_provider.dart';
import '../models/user_model.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _editing = false;
  bool _saving = false;
  bool _locating = false;

  final _nameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _teachKey = GlobalKey<SkillEditorState>();
  final _learnKey = GlobalKey<SkillEditorState>();
  List<String> _teach = [];
  List<String> _learn = [];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: color,
        content: Text(msg),
      ),
    );
  }

  void _startEdit(UserModel me) {
    _nameCtrl.text = me.name;
    _bioCtrl.text = me.bio;
    _teach = [...me.skillsToTeach];
    _learn = [...me.skillsToLearn];
    setState(() => _editing = true);
  }

  Future<void> _save(UserModel me) async {
    // Add anything typed but not yet added with the + button.
    _teachKey.currentState?.flushPending();
    _learnKey.currentState?.flushPending();

    if (_nameCtrl.text.trim().isEmpty) {
      _snack('Please enter your name', color: AppColors.red);
      return;
    }
    setState(() => _saving = true);
    try {
      final updated = me.copyWith(
        name: _nameCtrl.text.trim(),
        bio: _bioCtrl.text.trim(),
        skillsToTeach: _teach,
        skillsToLearn: _learn,
      );
      await ref.read(firebaseServiceProvider).saveUserProfile(updated);
      ref.read(authStateProvider.notifier).state = updated;
      if (mounted) setState(() => _editing = false);
      _snack('Profile updated ✨', color: AppColors.purple);
    } catch (e) {
      _snack('Could not save: $e', color: AppColors.red);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _updateLocation(UserModel me) async {
    setState(() => _locating = true);
    try {
      final pos = await ref.read(locationServiceProvider).getCurrentLocation();
      final updated = me.copyWith(latitude: pos.latitude, longitude: pos.longitude);
      await ref.read(firebaseServiceProvider).saveUserProfile(updated);
      ref.read(authStateProvider.notifier).state = updated;
      _snack('Location updated 📍', color: AppColors.teal);
    } catch (e) {
      _snack('Could not get location: $e', color: AppColors.red);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _signOut() async {
    await ref.read(firebaseServiceProvider).signOut();
    ref.read(authStateProvider.notifier).state = null;
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(authStateProvider);
    if (me == null) return const SizedBox.shrink();
    return _editing ? _buildEdit(me) : _buildView(me);
  }

  // ---------- VIEW MODE ----------
  Widget _buildView(UserModel me) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        GradientHeader(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: () => _startEdit(me),
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Edit'),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: UserAvatar(name: me.name, radius: 44),
              ),
              const SizedBox(height: 12),
              Text(
                me.name.isEmpty ? 'Your name' : me.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                me.bio.isEmpty ? 'No bio yet. Tap Edit to add one.' : me.bio,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, height: 1.35),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(46),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, size: 18, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      '${me.rating.toStringAsFixed(1)} rating',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel(
                      text: 'I CAN TEACH',
                      icon: Icons.school_rounded,
                      color: AppColors.green,
                    ),
                    const SizedBox(height: 10),
                    me.skillsToTeach.isEmpty
                        ? Text('Nothing yet', style: TextStyle(color: Colors.grey[500]))
                        : Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: me.skillsToTeach
                                .map((s) => SkillChip(label: s, color: AppColors.green))
                                .toList(),
                          ),
                  ],
                ),
              ),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel(
                      text: 'I WANT TO LEARN',
                      icon: Icons.lightbulb_rounded,
                      color: AppColors.orange,
                    ),
                    const SizedBox(height: 10),
                    me.skillsToLearn.isEmpty
                        ? Text('Nothing yet', style: TextStyle(color: Colors.grey[500]))
                        : Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: me.skillsToLearn
                                .map((s) => SkillChip(label: s, color: AppColors.orange))
                                .toList(),
                          ),
                  ],
                ),
              ),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel(
                      text: 'MY LOCATION',
                      icon: Icons.location_on_rounded,
                      color: AppColors.teal,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${me.latitude.toStringAsFixed(3)}, ${me.longitude.toStringAsFixed(3)}',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 10),
                    _locating
                        ? const Center(child: CircularProgressIndicator())
                        : OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: darken(AppColors.teal),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => _updateLocation(me),
                            icon: const Icon(Icons.my_location_rounded, size: 18),
                            label: const Text('Update my location'),
                          ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.red,
                  minimumSize: const Size.fromHeight(50),
                  side: const BorderSide(color: AppColors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _signOut,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign out', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------- EDIT MODE ----------
  Widget _buildEdit(UserModel me) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const GradientHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit profile',
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6),
              Text(
                'Update your details and skills any time',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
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
                maxLines: 3,
                decoration: fieldDecoration('Short bio', Icons.article_outlined),
              ),
              const SizedBox(height: 22),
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
              const SizedBox(height: 28),
              _saving
                  ? const Center(child: CircularProgressIndicator())
                  : Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () => setState(() => _editing = false),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.purple,
                              minimumSize: const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () => _save(me),
                            icon: const Icon(Icons.check_rounded),
                            label: const Text(
                              'Save changes',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ],
    );
  }
}
