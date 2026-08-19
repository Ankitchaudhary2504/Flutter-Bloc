import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import '../../app_colors/app_colors.dart';
import '../../blocs/connectivity/connectivity_bloc.dart';
import '../../helpers/common_widgets/app_primary_button.dart';

/// Shown whenever [ConnectivityBloc] reports the device is offline.
///
/// It is reached and left entirely by the router's redirect — this screen
/// never navigates. "Retry" just re-checks connectivity; if the device is
/// back online the redirect moves the user to wherever their auth state says
/// they belong.
class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Iconsax.wifi_square,
                  size: 64, color: AppColors.greyShade400),
              const SizedBox(height: 20),
              const Text(
                'No Internet Connection',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please check your connection and try again.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.greyShade500),
              ),
              const SizedBox(height: 28),
              AppPrimaryButton(
                label: 'Retry',
                onPressed: () => context
                    .read<ConnectivityBloc>()
                    .add(const ConnectivityRetryRequested()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
