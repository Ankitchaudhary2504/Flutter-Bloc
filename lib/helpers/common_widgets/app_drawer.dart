import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../app_colors/app_colors.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../models/auth/user_model.dart';
import 'app_network_image.dart';

/// App-wide navigation drawer with a session-aware header and a logout
/// confirmation dialog. Add/remove [_DrawerItem]s below for your app's real
/// navigation destinations.
///
/// Logging out only fires [AuthLogoutRequested] — it does NOT navigate. The
/// router's redirect sees the new unauthenticated state and moves to login by
/// itself (see `routes/app_router.dart`).
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    void close() => Navigator.of(context).pop();

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.80,
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      child: Column(
        children: [
          const _DrawerHeader(),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                // TODO: replace with your app's real navigation destinations.
                // Use `context.go(Routes.x)` after `close()` to navigate.
                _DrawerItem(
                  icon: Iconsax.home_2,
                  title: 'Home',
                  onTap: close,
                ),
                _DrawerItem(
                  icon: Iconsax.user,
                  title: 'My Profile',
                  onTap: close,
                ),
                _DrawerItem(
                  icon: Iconsax.setting_2,
                  title: 'Settings',
                  onTap: close,
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Divider(height: 1, color: AppColors.greyShade100),
                ),

                _DrawerItem(
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  textColor: AppColors.primaryColor,
                  iconColor: AppColors.primaryColor,
                  showChevron: false,
                  onTap: () {
                    close();
                    _confirmLogout(context);
                  },
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                final version = snapshot.data?.version ?? '';
                return Text(
                  version.isNotEmpty ? 'App version $version' : '',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.greyShade400,
                    letterSpacing: 0.2,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    // Captured before the await gap so we don't use a dead context after the
    // dialog closes.
    final authBloc = context.read<AuthBloc>();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: AppColors.primaryColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Logout',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.black87,
              ),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.black54,
            height: 1.4,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.greyShade500,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              // Fire and forget — the router redirect handles navigation.
              authBloc.add(const AuthLogoutRequested());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Logout',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Drawer header ──────────────────────────────────────────────────────────

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final UserModel? user = state.user;
        final name = user?.name ?? 'Guest';
        final initials = user?.initials ?? 'U';

        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primaryColorDark, AppColors.primaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.80),
                        width: 2,
                      ),
                    ),
                    child: ClipOval(
                      child: user != null && user.profilePicturePath.isNotEmpty
                          ? AppNetworkImage(
                              url: user.profilePicturePath,
                              width: 62,
                              height: 62,
                              fit: BoxFit.cover,
                              iconSize: 22,
                            )
                          : Center(
                              child: Text(
                                initials,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.3,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (user?.email.isNotEmpty ?? false) ...[
                    const SizedBox(height: 5),
                    Text(
                      user!.email,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.82),
                        fontWeight: FontWeight.w400,
                        height: 1.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Drawer menu item ─────────────────────────────────────────────────────────

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? textColor;
  final Color? iconColor;
  final bool showChevron;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.textColor,
    this.iconColor,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedText = textColor ?? AppColors.black87;
    final resolvedIcon = iconColor ?? AppColors.greyShade500;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 20, color: resolvedIcon),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: resolvedText,
                  letterSpacing: 0.1,
                ),
              ),
            ),
            if (showChevron)
              Icon(
                Iconsax.arrow_right_3,
                size: 15,
                color: AppColors.greyShade300,
              ),
          ],
        ),
      ),
    );
  }
}
