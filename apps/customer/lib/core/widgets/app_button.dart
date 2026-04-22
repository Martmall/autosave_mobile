import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// Three button variants matching the hybrid design:
///
///   AppButton.primary   → dark pill (surfaceInverted). The main CTA on most
///                         screens. "Log In", "Verify & Continue", "Book Now".
///   AppButton.accent    → gold pill. Commitment moments where brand warmth
///                         matters. "Book now" on the hero banner.
///   AppButton.secondary → transparent pill with border. Tertiary actions.
///                         "Cancel", "Skip", "Change dates".
///
/// All three use the same pill shape at 56px height with generous horizontal
/// padding. Loading state swaps content for a centered spinner matched to
/// the foreground color.
enum _Variant { primary, accent, secondary }

class AppButton extends StatelessWidget {
  const AppButton.primary({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.icon,
    this.fullWidth = true,
  }) : _variant = _Variant.primary;

  const AppButton.accent({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.icon,
    this.fullWidth = true,
  }) : _variant = _Variant.accent;

  const AppButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.icon,
    this.fullWidth = true,
  }) : _variant = _Variant.secondary;

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final bool fullWidth;
  final _Variant _variant;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);
    final disabled = onPressed == null && !loading;

    final (bg, fg, border) = switch (_variant) {
      _Variant.primary => (s.surfaceInverted, s.textInverted, null),
      _Variant.accent => (s.brandAccent, Colors.white, null),
      _Variant.secondary => (
          Colors.transparent,
          s.textPrimary,
          Border.all(color: s.borderStrong, width: 1),
        ),
    };

    final content = loading
        ? SizedBox(
            height: 20, width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation(fg),
            ),
          )
        : Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600,
                  color: fg, letterSpacing: 0.1,
                ),
              ),
            ],
          );

    final button = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      decoration: BoxDecoration(
        color: disabled ? bg.withOpacity(0.4) : bg,
        borderRadius: AppRadius.pillAll,
        border: border,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: loading ? null : onPressed,
          borderRadius: AppRadius.pillAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                vertical: 17, horizontal: AppSpacing.xxl),
            child: content,
          ),
        ),
      ),
    );

    return fullWidth
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}
