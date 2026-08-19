import 'package:equatable/equatable.dart';

/// The four states any data-driven screen can be in.
enum ScreenStatus { idle, loading, error, empty }

/// Base class for the state of any screen that loads data from the network.
///
/// Extend this (rather than [Equatable] directly) so the screen body can be
/// wrapped in [StateWrapper], which renders loading/error/empty for you. This
/// replaces the old GetX `BaseController` state machine — same four states,
/// now immutable and carried by the bloc's state instead of held in `.obs`
/// fields on a controller.
///
/// ```dart
/// final class ProfileState extends BaseBlocState {
///   const ProfileState({
///     super.status,
///     super.errorMessage,
///     this.profile,
///   });
///
///   final Profile? profile;
///
///   ProfileState copyWith({...}) => ...;
///
///   @override
///   List<Object?> get props => [status, errorMessage, profile];
/// }
/// ```
///
/// Form-only screens (login) don't need this — they show a button spinner and
/// a snackbar instead of a full-page state. See [LoginState].
abstract class BaseBlocState extends Equatable {
  const BaseBlocState({
    this.status = ScreenStatus.idle,
    this.errorMessage = '',
  });

  final ScreenStatus status;
  final String errorMessage;

  bool get isLoading => status == ScreenStatus.loading;
  bool get isError => status == ScreenStatus.error;
  bool get isEmpty => status == ScreenStatus.empty;
  bool get isIdle => status == ScreenStatus.idle;

  /// Subclasses MUST include `status` and `errorMessage` in their props.
  @override
  List<Object?> get props;
}
