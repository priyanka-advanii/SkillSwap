import 'package:flutter/material.dart';

class AppColors {
  static const Color purple = Color(0xFF6C4DF6);
  static const Color violet = Color(0xFF9B6BFF);
  static const Color pink = Color(0xFFFF5FA2);
  static const Color teal = Color(0xFF14B8A6);
  static const Color orange = Color(0xFFFF9F43);
  static const Color blue = Color(0xFF3B82F6);
  static const Color green = Color(0xFF22C55E);
  static const Color red = Color(0xFFEF4444);
  static const Color bg = Color(0xFFF6F4FF);
  static const Color ink = Color(0xFF1F1B3A);

  static const LinearGradient header = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6C4DF6), Color(0xFFB05CF0), Color(0xFFFF5FA2)],
  );

  static const LinearGradient bubble = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6C4DF6), Color(0xFF9B6BFF)],
  );
}

const List<Color> _avatarPalette = [
  Color(0xFF6C4DF6),
  Color(0xFFFF5FA2),
  Color(0xFF14B8A6),
  Color(0xFFFF9F43),
  Color(0xFF3B82F6),
  Color(0xFF22C55E),
  Color(0xFFB05CF0),
];

Color avatarColorFor(String name) {
  if (name.isEmpty) return AppColors.purple;
  final sum = name.codeUnits.fold<int>(0, (a, b) => a + b);
  return _avatarPalette[sum % _avatarPalette.length];
}

Color darken(Color c) => Color.alphaBlend(Colors.black.withAlpha(110), c);

InputDecoration fieldDecoration(String label, IconData icon, {String? hint}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: Icon(icon, color: AppColors.purple),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFE6E0FF)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.purple, width: 1.6),
    ),
  );
}

class UserAvatar extends StatelessWidget {
  final String name;
  final double radius;
  const UserAvatar({super.key, required this.name, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    final c = avatarColorFor(name);
    return Container(
      width: radius * 2,
      height: radius * 2,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c, c.withAlpha(170)],
        ),
      ),
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.85,
        ),
      ),
    );
  }
}

class GradientHeader extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const GradientHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 24),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: const BoxDecoration(
        gradient: AppColors.header,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(bottom: false, child: child),
    );
  }
}

class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin = const EdgeInsets.only(bottom: 14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withAlpha(22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class SkillChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool highlight;
  final VoidCallback? onDeleted;
  const SkillChip({
    super.key,
    required this.label,
    required this.color,
    this.highlight = false,
    this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = highlight ? Colors.white : darken(color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: highlight ? color : color.withAlpha(34),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (highlight) ...[
            const Icon(Icons.check_circle_rounded, size: 14, color: Colors.white),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
          if (onDeleted != null) ...[
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onDeleted,
              child: Icon(Icons.close_rounded, size: 15, color: textColor),
            ),
          ],
        ],
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  const SectionLabel({
    super.key,
    required this.text,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

class StatusPill extends StatelessWidget {
  final String text;
  final Color color;
  const StatusPill({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(36),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: darken(color),
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.purple.withAlpha(24),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 44, color: AppColors.purple),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

/// Add / remove skills as chips. Call flushPending() before saving so text that
/// was typed but not yet added is not lost.
class SkillEditor extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final Color color;
  final List<String> skills;
  final ValueChanged<List<String>> onChanged;

  const SkillEditor({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.color,
    required this.skills,
    required this.onChanged,
  });

  @override
  State<SkillEditor> createState() => SkillEditorState();
}

class SkillEditorState extends State<SkillEditor> {
  final _ctrl = TextEditingController();

  void flushPending() => _add();

  void _add() {
    final parts = _ctrl.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty);
    final updated = [...widget.skills];
    for (final p in parts) {
      if (!updated.any((s) => s.toLowerCase() == p.toLowerCase())) {
        updated.add(p);
      }
    }
    _ctrl.clear();
    widget.onChanged(updated);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(text: widget.label, icon: widget.icon, color: widget.color),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                onSubmitted: (_) => _add(),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: widget.color.withAlpha(90)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: widget.color.withAlpha(90)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: widget.color, width: 1.6),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _add,
              icon: const Icon(Icons.add_rounded),
              style: IconButton.styleFrom(backgroundColor: widget.color),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (widget.skills.isEmpty)
          Text(
            'Nothing added yet. Type a skill and press +',
            style: TextStyle(color: Colors.grey[500], fontSize: 12.5),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.skills
                .map(
                  (s) => SkillChip(
                    label: s,
                    color: widget.color,
                    onDeleted: () => widget.onChanged(
                      widget.skills.where((x) => x != s).toList(),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}
