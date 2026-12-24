import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Use Flutter's Material route explicitly so go_router cannot fall back to
/// a zero-duration page when detecting the app type.
MaterialPage<void> appPage(GoRouterState state, Widget child) =>
    MaterialPage<void>(
      key: state.pageKey,
      name: state.name ?? state.path,
      restorationId: state.pageKey.value,
      arguments: {...state.pathParameters, ...state.uri.queryParameters},
      child: child,
    );
