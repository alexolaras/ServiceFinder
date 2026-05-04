import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/config/routes/route_names.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_spacing.dart';
import '../../../../core/config/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/sf_gradient_button.dart';
import '../../../../core/widgets/sf_outlined_button.dart';
import '../../../../core/widgets/sf_text_field.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isSignUp = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_isSignUp) {
      context.read<AuthBloc>().add(
            AuthRegisterRequested(
              name: _emailController.text.split('@').first,
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
          );
    } else {
      context.read<AuthBloc>().add(
            AuthLoginRequested(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
          );
    }
  }

  void _toggleMode() {
    setState(() {
      _isSignUp = !_isSignUp;
      _formKey.currentState?.reset();
      _confirmPasswordController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            context.goNamed(RouteNames.home);
          } else if (state is AuthError) {
            final validationMessages = state.validationErrors?.entries
                .expand((e) => e.value)
                .join('\n');
            final displayMessage = validationMessages != null
                ? '${state.message}\n$validationMessages'
                : state.message;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(displayMessage),
                backgroundColor: AppColors.coral,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }
        },
        child: Stack(
          children: [
            // Background pattern
            Positioned.fill(
              child: SvgPicture.asset(
                'assets/svg/topo_pattern.svg',
                fit: BoxFit.cover,
              ),
            ),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    padding: const EdgeInsets.all(AppSpacing.xxxl),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppShadows.elevated,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // ── Logo ──
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Stack(
                                alignment: Alignment.center,
                                children: [
                                  Icon(Icons.location_on,
                                      color: AppColors.amber, size: 32),
                                  Positioned(
                                    bottom: 0,
                                    right: -4,
                                    child: Icon(Icons.build_rounded,
                                        color: AppColors.navy, size: 16),
                                  ),
                                ],
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                'ServiceFinder',
                                style: AppTextStyles.headlineLarge,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xxl),

                          // ── Title ──
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Text(
                              _isSignUp ? 'Create Account' : 'Welcome Back',
                              key: ValueKey(_isSignUp),
                              style: AppTextStyles.headlineMedium,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),

                          // ── Fields ──
                          AnimatedSize(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeInOut,
                            child: Column(
                              children: [
                                SfTextField(
                                  controller: _emailController,
                                  hint: 'Email',
                                  prefixIcon: const Icon(Icons.mail_outline,
                                      color: AppColors.textSecondary),
                                  keyboardType: TextInputType.emailAddress,
                                  validator: Validators.email,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                SfTextField(
                                  controller: _passwordController,
                                  hint: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline,
                                      color: AppColors.textSecondary),
                                  obscureText: true,
                                  validator: Validators.password,
                                  textInputAction: _isSignUp
                                      ? TextInputAction.next
                                      : TextInputAction.done,
                                ),
                                if (_isSignUp) ...[
                                  const SizedBox(height: AppSpacing.md),
                                  SfTextField(
                                    controller: _confirmPasswordController,
                                    hint: 'Confirm Password',
                                    prefixIcon: const Icon(Icons.lock_outline,
                                        color: AppColors.textSecondary),
                                    obscureText: true,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please confirm your password';
                                      }
                                      if (value != _passwordController.text) {
                                        return 'Passwords do not match';
                                      }
                                      return null;
                                    },
                                    textInputAction: TextInputAction.done,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (!_isSignUp)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () =>
                                    context.pushNamed(RouteNames.forgotPassword),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.sm,
                                  ),
                                ),
                                child: Text(
                                  'Forgot password?',
                                  style: AppTextStyles.bodySmall,
                                ),
                              ),
                            ),
                          const SizedBox(height: AppSpacing.lg),

                          // ── Submit button ──
                          BlocBuilder<AuthBloc, AuthState>(
                            builder: (context, state) {
                              return SfGradientButton(
                                text: _isSignUp ? 'Create Account' : 'Sign In',
                                isLoading: state is AuthLoading,
                                onPressed: _onSubmit,
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // ── "Or continue with" divider ──
                          Row(
                            children: [
                              Expanded(
                                child: Divider(color: Colors.grey.shade200),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md),
                                child: Text(
                                  'Or continue with',
                                  style: AppTextStyles.bodySmall,
                                ),
                              ),
                              Expanded(
                                child: Divider(color: Colors.grey.shade200),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // ── Social buttons — 2-column grid ──
                          Row(
                            children: [
                              Expanded(
                                child: SfOutlinedButton(
                                  text: 'Google',
                                  iconWidget: const Icon(Icons.g_mobiledata,
                                      size: 22,
                                      color: AppColors.textPrimary),
                                  color: AppColors.textPrimary,
                                  onPressed: () {},
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: SfOutlinedButton(
                                  text: 'Apple',
                                  icon: Icons.apple,
                                  color: AppColors.textPrimary,
                                  onPressed: () {},
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xxl),

                          // ── Bottom toggle link ──
                          GestureDetector(
                            onTap: _toggleMode,
                            child: RichText(
                              text: TextSpan(
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                                children: [
                                  TextSpan(
                                    text: _isSignUp
                                        ? 'Already have an account? '
                                        : "Don't have an account? ",
                                  ),
                                  TextSpan(
                                    text: _isSignUp ? 'Sign in' : 'Sign up',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.amber,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
