import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shared lightweight fade transition for fast mobile navigation.
CustomTransitionPage<void> fastPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 140),
    reverseTransitionDuration: const Duration(milliseconds: 120),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}
