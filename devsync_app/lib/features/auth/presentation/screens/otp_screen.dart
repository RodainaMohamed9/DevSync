import 'dart:async';
import 'package:devsync/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:devsync/features/auth/presentation/cubit/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/auth/presentation/screens/reset_password_screen.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final bool isForPasswordReset;

  const OtpScreen({super.key, required this.email, required this.isForPasswordReset});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _timer;
  int _start = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    // Auto-focus the hidden text field to trigger keyboard
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _startTimer() {
    setState(() {
      _start = 60;
      _canResend = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_start == 0) {
        setState(() {
          _timer?.cancel();
          _canResend = true;
        });
      } else {
        setState(() {
          _start--;
        });
      }
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _focusNode.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: colors.textMain, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: colors.error),
            );
          }
          if (state is AuthOtpVerified && widget.isForPasswordReset) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ResetPasswordScreen(email: state.email)));
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return GestureDetector(
            onTap: () => _focusNode.requestFocus(), // Keep focus on tapping anywhere
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Text
                    Text(
                      'Verify your email',
                      style: TextStyle(
                        color: colors.textMain,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    RichText(
                      text: TextSpan(
                        text: 'We sent a 6-digit code to\n',
                        style: TextStyle(color: colors.textSecondary, fontSize: 15, height: 1.5),
                        children: [
                          TextSpan(text: widget.email, style: TextStyle(color: colors.textMain, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Custom OTP Input
                    Stack(
                      children: [
                        // Hidden TextField to capture input
                        Opacity(
                          opacity: 0,
                          child: TextField(
                            controller: _otpController,
                            focusNode: _focusNode,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            onChanged: (value) => setState(() {}),
                          ),
                        ),
                        // Visual representation (6 boxes)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(6, (index) {
                            bool isFocused = _otpController.text.length == index && _focusNode.hasFocus;
                            bool isFilled = _otpController.text.length > index;

                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 48,
                              height: 60,
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isFocused 
                                      ? colors.primary 
                                      : isFilled 
                                          ? colors.primary.withOpacity(0.5) 
                                          : colors.border,
                                  width: isFocused ? 2 : 1,
                                ),
                                boxShadow: isFocused ? [
                                  BoxShadow(
                                    color: colors.primary.withOpacity(0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  )
                                ] : [],
                              ),
                              child: Center(
                                child: Text(
                                  isFilled ? _otpController.text[index] : '',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: colors.textMain,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Timer / Resend
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _canResend ? "Didn't receive the code? " : "Resend code in ",
                          style: TextStyle(color: colors.textSecondary, fontSize: 14),
                        ),
                        _canResend
                            ? TextButton(
                                onPressed: () {
                                  context.read<AuthCubit>().sendOtpForPasswordReset(widget.email);
                                  _startTimer();
                                },
                                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                                child: Text('Resend', style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold, fontSize: 14)),
                              )
                            : Text(
                                '00:${_start.toString().padLeft(2, '0')}',
                                style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                      ],
                    ),
                    const SizedBox(height: 48),

                    // Verify Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: (isLoading || _otpController.text.length < 6) ? null : () {
                          context.read<AuthCubit>().verifyOtp(
                            widget.email, 
                            _otpController.text, 
                            isForPasswordReset: widget.isForPasswordReset
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                          disabledBackgroundColor: colors.primary.withOpacity(0.3),
                          disabledForegroundColor: Colors.white.withOpacity(0.5),
                        ),
                        child: isLoading
                            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Verify Code', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}