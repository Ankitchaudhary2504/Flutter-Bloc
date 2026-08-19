import 'package:flutter/material.dart';
import '../../app_colors/app_colors.dart';

enum _LoaderVariant { button, small, fullScreen }

/// Standard loading indicator with three sizes.
/// Uses a plain [CircularProgressIndicator] by default — swap the
/// `fullScreen`/`small` cases for a branded loader asset if you have one.
class AppLoader extends StatelessWidget {
  final _LoaderVariant _variant;

  const AppLoader.button({super.key}) : _variant = _LoaderVariant.button;
  const AppLoader.small({super.key}) : _variant = _LoaderVariant.small;
  const AppLoader.fullScreen({super.key}) : _variant = _LoaderVariant.fullScreen;

  @override
  Widget build(BuildContext context) {
    switch (_variant) {
      case _LoaderVariant.button:
        return const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2.0,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        );
      case _LoaderVariant.small:
        return const Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
          ),
        );
      case _LoaderVariant.fullScreen:
        return const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
          ),
        );
    }
  }
}
