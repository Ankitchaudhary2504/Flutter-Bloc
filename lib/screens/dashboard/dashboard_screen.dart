import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import '../../app_colors/app_colors.dart';
import '../../helpers/common_widgets/app_drawer.dart';
import '../../helpers/common_widgets/app_tab_placeholder.dart';
import 'bloc/dashboard_bloc.dart';

/// Bottom-nav shell wired to [DashboardBloc]. Swap the two placeholder tabs
/// below for your app's real feature screens as you build them.
///
/// Each real tab should get its own bloc, provided by a [BlocProvider] around
/// that tab's widget — not added to [DashboardBloc], which only owns the
/// selected index.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const _tabs = [
    AppTabPlaceholder(icon: Iconsax.home_2, label: 'Home'),
    AppTabPlaceholder(icon: Iconsax.user, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: const Text(
          'Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      drawer: const AppDrawer(),
      body: BlocSelector<DashboardBloc, DashboardState, int>(
        selector: (state) => state.currentIndex,
        builder: (context, currentIndex) => IndexedStack(
          index: currentIndex,
          children: _tabs,
        ),
      ),
      bottomNavigationBar: BlocSelector<DashboardBloc, DashboardState, int>(
        selector: (state) => state.currentIndex,
        builder: (context, currentIndex) => BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) =>
              context.read<DashboardBloc>().add(DashboardTabChanged(index)),
          selectedItemColor: AppColors.primaryColor,
          unselectedItemColor: AppColors.greyShade400,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Iconsax.home_2), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Iconsax.user), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
