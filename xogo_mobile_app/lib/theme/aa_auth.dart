import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';

/// The frame shared by sign-in, sign-up and password reset: the logo, a large
/// title, then the form, on the app's canvas. A back button shows when there
/// is a page to go back to.
class AaAuthScaffold extends StatelessWidget {
  const AaAuthScaffold({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: AaColors.canvas.resolveFrom(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 44,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: canPop
                      ? CupertinoNavigationBarBackButton(
                          color: AaColors.accent.resolveFrom(context),
                          onPressed: () => Navigator.of(context).maybePop(),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: const AaLogo(height: 40),
              ),
              const SizedBox(height: 32),
              Text(
                title,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: AaColors.label.resolveFrom(context),
                ),
              ),
              const SizedBox(height: 24),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// A text field in the app's style, with its label above the input.
class AaTextField extends StatelessWidget {
  const AaTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.obscureText = false,
    this.keyboardType,
    this.suffix,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AaColors.secondaryLabel.resolveFrom(context),
              ),
            ),
          ),
          TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: TextStyle(fontSize: 17, color: AaColors.label.resolveFrom(context)),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: AaColors.secondaryLabel.resolveFrom(context).withValues(alpha: 0.6)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              suffixIcon: suffix,
            ),
          ),
        ],
      ),
    );
  }
}

/// A line of text with a link after it, such as "Don't have an account? Sign up".
class AaTextLink extends StatelessWidget {
  const AaTextLink({super.key, this.lead, required this.label, required this.onPressed});

  final String? lead;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // At its own width, so an Align around it can place it; centred otherwise.
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (lead != null)
          Text(lead!, style: TextStyle(fontSize: 15, color: AaColors.secondaryLabel.resolveFrom(context))),
        CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          onPressed: onPressed,
          child: Text(label,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AaColors.accent.resolveFrom(context))),
        ),
      ],
    );
  }
}
