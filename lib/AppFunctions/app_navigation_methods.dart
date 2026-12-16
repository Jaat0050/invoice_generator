import 'package:flutter/material.dart';

class NavigationMethods {
  PageRoute<T> _createRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fadeAnimation = animation.drive(
          Tween<double>(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.linear)),
        );
        return FadeTransition(opacity: fadeAnimation, child: child);
      },
    );
  }

  Future<T?> pushNavigation<T>(BuildContext context, Widget page) =>
      Navigator.push<T>(context, _createRoute<T>(page));

  Future<T?> pushReplacementNavigation<T, TO>(BuildContext context, Widget page) =>
      Navigator.pushReplacement<T, TO>(context, _createRoute<T>(page));

  Future<T?> pushAndRemoveUntilNavigation<T>(BuildContext context, Widget page) =>
      Navigator.pushAndRemoveUntil<T>(context, _createRoute<T>(page), (route) => false);

  void goBack(BuildContext context) {
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  void goBackWithResult<T>(BuildContext context, [T? result]) {
    if (Navigator.canPop(context)) Navigator.pop(context, result);
  }
}

NavigationMethods appNavigationMethods = NavigationMethods();
