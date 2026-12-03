import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/account/sign_in_page.dart';

/// The Account tab's sign-in: the shared sign-in page, without the guest button.
class SignInPageInApp extends StatelessWidget {
  const SignInPageInApp({super.key});

  @override
  Widget build(BuildContext context) => const SignInPage(showGuest: false);
}
