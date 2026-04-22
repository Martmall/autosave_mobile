import 'dart:async';

import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';

import '../../../../core/providers/api_providers.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../providers/auth_controller.dart';

class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({
    super.key,
    required this.phone,
    this.maskedDestinations = const {},
  });

  final String phone;
  final Map<String, String> maskedDestinations;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  bool _resending = false;
  String? _error;

  Timer? _timer;
  int _secondsRemaining = 60;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    _timer?.cancel();
    _secondsRemaining = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_secondsRemaining > 0) _secondsRemaining--;
        if (_secondsRemaining == 0) t.cancel();
      });
    });
  }

  Future<void> _verify(String code) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await ref.read(authApiProvider).verifyCustomerOtp(
            phone: widget.phone,
            code: code,
          );
      await ref.read(authControllerProvider.notifier).setSignedIn(
            token: result.token,
            user: result.user,
          );
      // Router will redirect to /home automatically via auth state watch.
    } on ApiError catch (e) {
      setState(() {
        _error = e.userFacingMessage;
        _ctrl.clear();
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    if (_secondsRemaining > 0) return;
    setState(() => _resending = true);

    try {
      await ref.read(authApiProvider).requestCustomerOtp(phone: widget.phone);
      if (!mounted) return;
      _startResendTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('New code sent.'),
          duration: Duration(seconds: 2),
        ),
      );
    } on ApiError catch (e) {
      setState(() => _error = e.userFacingMessage);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final destinations = widget.maskedDestinations;

    final pinDefault = PinTheme(
      width: 52,
      height: 60,
      textStyle: const TextStyle(
        fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.navy900,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
    );
    final pinFocused = pinDefault.copyWith(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.navy900, width: 2),
      ),
    );
    final pinSubmitted = pinDefault.copyWith(
      decoration: BoxDecoration(
        color: AppColors.navy50,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.navy900, width: 2),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter the code',
                style: textTheme.displayLarge?.copyWith(fontSize: 28),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text.rich(
                TextSpan(
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary, height: 1.5,
                  ),
                  children: [
                    const TextSpan(text: 'We sent a 6-digit code to '),
                    if (destinations['whatsapp'] != null)
                      TextSpan(
                        text: destinations['whatsapp'],
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink),
                      )
                    else
                      TextSpan(
                        text: widget.phone,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink),
                      ),
                    if (destinations['email'] != null) ...[
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: destinations['email'],
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink),
                      ),
                    ],
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxxl),

              Pinput(
                controller: _ctrl,
                length: 6,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                defaultPinTheme: pinDefault,
                focusedPinTheme: pinFocused,
                submittedPinTheme: pinSubmitted,
                onCompleted: _verify,
              ),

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

              Center(
                child: _secondsRemaining > 0
                    ? Text(
                        'Resend in 0:${_secondsRemaining.toString().padLeft(2, '0')}',
                        style: textTheme.bodyMedium,
                      )
                    : TextButton(
                        onPressed: _resending ? null : _resend,
                        child: Text(
                          _resending ? 'Sending…' : 'Resend code',
                          style: const TextStyle(
                            color: AppColors.navy900,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: AppSpacing.lg),

              AppButton.primary(
                label: 'Verify & continue',
                loading: _loading,
                onPressed: _ctrl.text.length == 6 ? () => _verify(_ctrl.text) : null,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
