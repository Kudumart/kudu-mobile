import 'package:flutter/material.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/core/services/utility_storage_service.dart';
import 'package:kudu/models/enums_and_extensions.dart';

/// One consistent answer to "you need an account for that".
///
/// Instead of silently throwing guests into a sign-up flow (which differed
/// per button), every gated action shows the same sheet: a short reason,
/// Sign in, or Create account.
abstract class AuthGate {
  static bool get isLoggedIn => StorageService().getBool('isLoggedIn') ?? false;

  /// Returns true when the user is signed in; otherwise shows the sheet and
  /// returns false. Usage: `if (!AuthGate.require(context)) return;`
  static bool require(
    BuildContext context, {
    String title = 'Sign in to continue',
    String message =
        'Create a free KuduMart account or sign in to chat with sellers, save items and check out.',
    UserType userType = UserType.customer,
  }) {
    if (isLoggedIn) return true;
    show(context, title: title, message: message, userType: userType);
    return false;
  }

  static Future<void> show(
    BuildContext context, {
    String title = 'Sign in to continue',
    String message =
        'Create a free KuduMart account or sign in to chat with sellers, save items and check out.',
    UserType userType = UserType.customer,
  }) {
    return KuduModal.showSheet<void>(
      context: context,
      child: Builder(builder: (sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              userType == UserType.vendor
                  ? AppUiImage.illoStore
                  : AppUiImage.illoBag,
              height: 150,
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: KuduTypography.headlineLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: KuduTypography.bodyMedium,
            ),
            const SizedBox(height: 24),
            KuduButton(
              label: 'Sign in',
              onPressed: () {
                Navigator.of(sheetContext).pop();
                const SignInScreenRoute().push(context);
              },
            ),
            const SizedBox(height: 10),
            KuduButton(
              label: userType == UserType.vendor
                  ? 'Open a seller account'
                  : 'Create an account',
              variant: KuduButtonVariant.outline,
              onPressed: () {
                Navigator.of(sheetContext).pop();
                SignUpOptionsScreenRoute(userType).push(context);
              },
            ),
          ],
        );
      }),
    );
  }
}
