import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import '../../../app_colors/app_colors.dart';
import '../../../helpers/common_widgets/app_primary_button.dart';
import '../../../helpers/common_widgets/app_text_field.dart';
import '../../../helpers/common_widgets/common_snackbar.dart';
import '../../../helpers/validators.dart';
import 'bloc/login_bloc.dart';

/// Email/password login form.
///
/// Stateful only because it owns the [TextEditingController]s and the
/// [Form] key — all *logic* state lives in [LoginBloc]. Text changes are
/// pushed into the bloc via events; the bloc never pushes text back, which
/// avoids the cursor-jumping you get when a controller is rebuilt from state.
///
/// This screen never navigates. On success [LoginBloc] notifies [AuthBloc],
/// and the router's redirect takes it from there.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    // Seeded from the bloc so the dev-bypass pre-fill (AppFlags.devBypassLogin)
    // shows up in the fields.
    final initial = context.read<LoginBloc>().state;
    _emailController = TextEditingController(text: initial.email);
    _passwordController = TextEditingController(text: initial.password);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<LoginBloc>().add(const LoginSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: BlocListener<LoginBloc, LoginState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            if (state.status == LoginStatus.failure) {
              CommonSnackbar.error(
                title: 'Login Failed',
                message: state.errorMessage,
              );
            }
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome back',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sign in to continue',
                    style:
                        TextStyle(fontSize: 14, color: AppColors.greyShade500),
                  ),
                  const SizedBox(height: 32),

                  AppTextField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'you@example.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: AppValidators.email,
                    prefixIcon: const Icon(Iconsax.sms, size: 20),
                    onChanged: (value) => context
                        .read<LoginBloc>()
                        .add(LoginEmailChanged(value)),
                  ),
                  const SizedBox(height: 16),

                  BlocSelector<LoginBloc, LoginState, bool>(
                    selector: (state) => state.obscurePassword,
                    builder: (context, obscurePassword) {
                      return AppTextField(
                        controller: _passwordController,
                        label: 'Password',
                        hint: 'Enter your password',
                        obscureText: obscurePassword,
                        textInputAction: TextInputAction.done,
                        validator: (value) =>
                            AppValidators.required(value, 'Password'),
                        prefixIcon: const Icon(Iconsax.lock, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePassword ? Iconsax.eye : Iconsax.eye_slash,
                            size: 20,
                          ),
                          onPressed: () => context
                              .read<LoginBloc>()
                              .add(const LoginPasswordVisibilityToggled()),
                        ),
                        onChanged: (value) => context
                            .read<LoginBloc>()
                            .add(LoginPasswordChanged(value)),
                        onFieldSubmitted: (_) => _submit(),
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  BlocSelector<LoginBloc, LoginState, bool>(
                    selector: (state) => state.isLoading,
                    builder: (context, isLoading) {
                      return AppPrimaryButton(
                        label: 'Login',
                        isLoading: isLoading,
                        onPressed: _submit,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
