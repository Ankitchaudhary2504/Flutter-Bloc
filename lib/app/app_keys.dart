import 'package:flutter/material.dart';

/// Global keys owned by the root [MaterialApp.router].
///
/// These exist so a handful of *cross-cutting* concerns can reach the widget
/// tree without a [BuildContext]:
///
/// - [appNavigatorKey]  → given to [GoRouter] as its `navigatorKey`, so the
///   router (and anything holding it) shares one root [Navigator].
/// - [appScaffoldMessengerKey] → lets [CommonSnackbar] show a snackbar from a
///   listener/bloc that has no context (e.g. the API error listener).
///
/// This is the ONLY sanctioned context-free access to the tree. Do not add
/// more globals here — screens must use their own [BuildContext].
final GlobalKey<NavigatorState> appNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'appNavigatorKey');

final GlobalKey<ScaffoldMessengerState> appScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>(debugLabel: 'appScaffoldMessengerKey');
