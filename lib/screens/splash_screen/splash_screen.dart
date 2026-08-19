import 'package:flutter/material.dart';
import '../../app_colors/app_colors.dart';

/// Branding screen shown while [AuthBloc] resolves the restored session.
///
/// Intentionally has no bloc of its own: [AuthBloc] starts in
/// [AuthStatus.unknown], the router's redirect pins the app here while that
/// holds, and the moment the status resolves the redirect moves on to
/// login or dashboard. Nothing to wire up.
///
/// TODO: replace the placeholder icon below with your app logo
/// (see lib/app_images/app_images.dart).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: Center(
        child: Icon(Icons.apps_rounded, size: 72, color: AppColors.white),
      ),
    );
  }
}
