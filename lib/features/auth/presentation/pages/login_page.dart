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
  final _nameController = TextEditingController();
  bool _isSignUp = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_isSignUp) {
      context.read<AuthBloc>().add(
            AuthRegisterRequested(
              name: _nameController.text.trim(),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            context.goNamed(RouteNames.home);
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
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

            // Content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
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
                          // Logo
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Stack(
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

                          // Toggle bar
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.offWhite,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.full),
                            ),
                            child: Row(
                              children: [
                                _TabButton(
                                  label: 'Sign In',
                                  isActive: !_isSignUp,
                                  onTap: () =>
                                      setState(() => _isSignUp = false),
                                ),
                                _TabButton(
                                  label: 'Sign Up',
                                  isActive: _isSignUp,
                                  onTap: () =>
                                      setState(() => _isSignUp = true),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),

                          // Title
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              _isSignUp ? 'Create Account' : 'Welcome Back',
                              key: ValueKey(_isSignUp),
                              style: AppTextStyles.headlineMedium,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),

                          // Form fields
                          AnimatedSize(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            child: Column(
                              children: [
                                if (_isSignUp) ...[
                                  SfTextField(
                                    controller: _nameController,
                                    hint: 'Full Name',
                                    prefixIcon: const Icon(
                                        Icons.person_outline,
                                        color: AppColors.textSecondary),
                                    validator: Validators.required,
                                    textInputAction: TextInputAction.next,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                ],
                                SfTextField(
                                  controller: _emailController,
                                  hint: 'Email',
                                  prefixIcon: const Icon(
                                      Icons.mail_outline,
                                      color: AppColors.textSecondary),
                                  keyboardType: TextInputType.emailAddress,
                                  validator: Validators.email,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                SfTextField(
                                  controller: _passwordController,
                                  hint: 'Password',
                                  prefixIcon: const Icon(
                                      Icons.lock_outline,
                                      color: AppColors.textSecondary),
                                  obscureText: true,
                                  validator: Validators.password,
                                  textInputAction: TextInputAction.done,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),

                          // CTA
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

                          // Divider
                          Row(
                            children: [
                              const Expanded(
                                  child: Divider(color: AppColors.offWhite)),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md),
                                child: Text('or',
                                    style: AppTextStyles.bodySmall),
                              ),
                              const Expanded(
                                  child: Divider(color: AppColors.offWhite)),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // Social buttons
                          SfOutlinedButton(
                            text: 'Continue with Google',
                            iconWidget: const Icon(Icons.g_mobiledata,
                                size: 24, color: AppColors.textPrimary),
                            color: AppColors.textPrimary,
                            fullWidth: true,
                            onPressed: () {},
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SfOutlinedButton(
                            text: 'Continue with Apple',
                            icon: Icons.apple,
                            color: AppColors.textPrimary,
                            fullWidth: true,
                            onPressed: () {},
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

class _TabButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.full),
            boxShadow: isActive ? AppShadows.subtle : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
