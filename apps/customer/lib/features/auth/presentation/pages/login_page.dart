import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/api_providers.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _showEmail = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final raw = _phoneCtrl.text.trim();
    if (raw.isEmpty || raw.length < 10) {
      setState(() => _error = 'Enter a valid phone number.');
      return;
    }

    final phone = _normalizePhone(raw);

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await ref.read(authApiProvider).requestCustomerOtp(
            phone: phone,
            email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
          );
      if (!mounted) return;
      context.push(Routes.otp, extra: {
        'phone': phone,
        'masked': result.maskedDestinations,
      });
    } on ApiError catch (e) {
      setState(() => _error = e.userFacingMessage);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Normalize a Nigerian phone number into E.164 form.
  String _normalizePhone(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0') && digits.length == 11) {
      return '+234${digits.substring(1)}';
    }
    if (digits.startsWith('234')) return '+$digits';
    if (input.startsWith('+')) return '+$digits';
    return '+$digits';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.lg),

              // Back icon tile (decorative — no navigation possible here).
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.directions_car_rounded,
                  color: AppColors.navy900, size: 22,
                ),
              ),

              const SizedBox(height: AppSpacing.huge),

              Text('Welcome back', style: textTheme.displayLarge?.copyWith(fontSize: 28)),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Enter your phone number to sign in.\nWe\'ll send a code to your WhatsApp and email.',
                style: textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
              ),

              const SizedBox(height: AppSpacing.xxxl),

              Text('Phone number',
                  style: textTheme.titleSmall?.copyWith(color: AppColors.inkSoft)),
              const SizedBox(height: AppSpacing.sm),

              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 17),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: AppRadius.card,
                      border: Border.all(
                          color: AppColors.border, width: 0.5),
                    ),
                    child: const Row(
                      children: [
                        Text('🇳🇬', style: TextStyle(fontSize: 20)),
                        SizedBox(width: 6),
                        Text(
                          '+234',
                          style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      controller: _phoneCtrl,
                      autofocus: true,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(11),
                      ],
                      style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w500,
                      ),
                      decoration: const InputDecoration(
                        hintText: '813 000 0000',
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // Optional email — collapsed by default to keep the screen clean.
              TextButton.icon(
                onPressed: () =>
                    setState(() => _showEmail = !_showEmail),
                icon: Icon(
                  _showEmail
                      ? Icons.remove_circle_outline
                      : Icons.add_circle_outline,
                  size: 16,
                  color: AppColors.navy900,
                ),
                label: Text(_showEmail
                    ? 'Hide email'
                    : 'Add email for extra security'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),

              if (_showEmail) ...[
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: 'you@example.com'),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'You\'ll receive the login code on WhatsApp and email.',
                  style: textTheme.bodySmall,
                ),
              ],

              if (_error != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.red50,
                    borderRadius: AppRadius.cardSmall,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          size: 18, color: AppColors.red800),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 13, color: AppColors.red800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const Spacer(),

              AppButton.primary(
                label: 'Continue',
                onPressed: _loading ? null : _submit,
                loading: _loading,
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Text(
                  'By continuing you agree to our Terms & Privacy.',
                  style: textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
