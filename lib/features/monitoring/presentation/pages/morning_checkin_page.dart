import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/app_colors.dart';

/// Morning check-in screen with sleep rating and symptoms.
class MorningCheckinPage extends StatefulWidget {
  const MorningCheckinPage({super.key});

  @override
  State<MorningCheckinPage> createState() => _MorningCheckinPageState();
}

class _MorningCheckinPageState extends State<MorningCheckinPage> {
  int _sleepRating = 3;
  String _feeling = 'neutral';
  int _wakeCount = 1;
  bool _noticedSnoring = false;
  bool _hadDryMouth = false;
  bool _hadHeadache = false;
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    context.go(AppRoutes.sleepReport);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Morning Check-in'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.homeDashboard),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Good Morning!',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tell us about your sleep last night.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 32),

            // Sleep quality rating
            Text('How did you sleep?', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(5, (index) {
                final rating = index + 1;
                final isSelected = rating == _sleepRating;
                return GestureDetector(
                  onTap: () => setState(() => _sleepRating = rating),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.violet.withOpacity(0.2)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.violet
                            : theme.dividerColor,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Text(
                      _ratingEmoji(rating),
                      style: TextStyle(fontSize: isSelected ? 28 : 24),
                    ),
                  ),
                );
              }),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _ratingLabel(_sleepRating),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.violet,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // How you feel
            Text('How do you feel?', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FeelingChip(
                  label: 'Refreshed',
                  icon: Icons.wb_sunny,
                  isSelected: _feeling == 'refreshed',
                  onTap: () => setState(() => _feeling = 'refreshed'),
                ),
                _FeelingChip(
                  label: 'Neutral',
                  icon: Icons.sentiment_neutral,
                  isSelected: _feeling == 'neutral',
                  onTap: () => setState(() => _feeling = 'neutral'),
                ),
                _FeelingChip(
                  label: 'Tired',
                  icon: Icons.bedtime,
                  isSelected: _feeling == 'tired',
                  onTap: () => setState(() => _feeling = 'tired'),
                ),
                _FeelingChip(
                  label: 'Groggy',
                  icon: Icons.cloud,
                  isSelected: _feeling == 'groggy',
                  onTap: () => setState(() => _feeling = 'groggy'),
                ),
                _FeelingChip(
                  label: 'Headache',
                  icon: Icons.sick,
                  isSelected: _feeling == 'headache',
                  onTap: () => setState(() => _feeling = 'headache'),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Remembered waking count
            Text('Times you woke up', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(
                  onPressed: _wakeCount > 0
                      ? () => setState(() => _wakeCount--)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                  color: AppColors.violet,
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Text(
                    '$_wakeCount',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _wakeCount++),
                  icon: const Icon(Icons.add_circle_outline),
                  color: AppColors.violet,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Symptoms
            Text('Symptoms', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _noticedSnoring,
              onChanged: (v) => setState(() => _noticedSnoring = v ?? false),
              title: const Text('Noticed or was told about snoring'),
              activeColor: AppColors.violet,
              contentPadding: EdgeInsets.zero,
            ),
            CheckboxListTile(
              value: _hadDryMouth,
              onChanged: (v) => setState(() => _hadDryMouth = v ?? false),
              title: const Text('Woke up with dry mouth'),
              activeColor: AppColors.violet,
              contentPadding: EdgeInsets.zero,
            ),
            CheckboxListTile(
              value: _hadHeadache,
              onChanged: (v) => setState(() => _hadHeadache = v ?? false),
              title: const Text('Morning headache'),
              activeColor: AppColors.violet,
              contentPadding: EdgeInsets.zero,
            ),

            const SizedBox(height: 24),

            // Notes
            Text('Notes (optional)', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Any additional observations about your sleep...',
              ),
            ),

            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _submit,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text('Submit & View Report'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _ratingEmoji(int rating) {
    switch (rating) {
      case 1:
        return '\u{1F634}'; // sleeping face
      case 2:
        return '\u{1F615}'; // confused
      case 3:
        return '\u{1F610}'; // neutral
      case 4:
        return '\u{1F60A}'; // smiling
      case 5:
        return '\u{1F60D}'; // heart eyes
      default:
        return '\u{1F610}';
    }
  }

  String _ratingLabel(int rating) {
    switch (rating) {
      case 1:
        return 'Terrible';
      case 2:
        return 'Poor';
      case 3:
        return 'Average';
      case 4:
        return 'Good';
      case 5:
        return 'Excellent';
      default:
        return '';
    }
  }
}

class _FeelingChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _FeelingChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.violet.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.violet : Theme.of(context).dividerColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? AppColors.violet
                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? AppColors.violet
                    : Theme.of(context).colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
