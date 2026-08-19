import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'base_bloc_state.dart';
import 'common_widgets/app_empty_state.dart';
import 'common_widgets/app_error_view.dart';
import 'common_widgets/app_loader.dart';

/// Renders the right widget for a bloc's current [ScreenStatus], so screens
/// don't repeat loading/error/empty boilerplate.
///
/// Both type arguments are required because Dart can't infer them from the
/// widget tree:
///
/// ```dart
/// StateWrapper<ProfileBloc, ProfileState>(
///   onRetry: () => context.read<ProfileBloc>().add(const ProfileRequested()),
///   child: const ProfileBody(),
/// )
/// ```
///
/// It rebuilds only when `status`/`errorMessage` change — your content widget
/// should use its own [BlocBuilder]/[BlocSelector] for data changes, so a list
/// refresh doesn't rebuild the whole wrapper.
class StateWrapper<B extends StateStreamable<S>, S extends BaseBlocState>
    extends StatelessWidget {
  const StateWrapper({
    super.key,
    required this.child,
    this.loadingWidget,
    this.errorWidget,
    this.emptyWidget,
    this.onRetry,
  });

  /// Shown when the status is [ScreenStatus.idle].
  final Widget child;

  final Widget? loadingWidget;
  final Widget? errorWidget;
  final Widget? emptyWidget;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<B, S>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.errorMessage != current.errorMessage,
      builder: (context, state) {
        switch (state.status) {
          case ScreenStatus.loading:
            return loadingWidget ?? const AppLoader.fullScreen();
          case ScreenStatus.error:
            return errorWidget ??
                AppErrorView(message: state.errorMessage, onRetry: onRetry);
          case ScreenStatus.empty:
            return emptyWidget ??
                const AppEmptyState(
                  icon: Iconsax.box,
                  message: 'No data found',
                );
          case ScreenStatus.idle:
            return child;
        }
      },
    );
  }
}
