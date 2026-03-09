import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/l10n/app_strings.dart';

/// Bannière de conseil (tutoriel première partie). Affiche un message et un bouton « Compris ».
class TutorialBanner extends StatelessWidget {
  const TutorialBanner({
    super.key,
    required this.message,
    required this.locale,
    required this.onGotIt,
  });

  final String message;
  final Locale locale;
  final VoidCallback onGotIt;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryAmber.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: AppTheme.primaryAmber, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onGotIt,
            child: Text(AppStrings.get(locale, 'tutorial_got_it')),
          ),
        ],
      ),
    );
  }
}
