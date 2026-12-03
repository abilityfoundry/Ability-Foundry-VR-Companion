import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/api/api_client.dart';
import 'package:xogo_mobile_app/api/caretaker_api.dart';
import 'package:xogo_mobile_app/api/models.dart';
import 'package:xogo_mobile_app/env/colors.dart';
import 'package:xogo_mobile_app/local_remote_test.dart';
import 'package:xogo_mobile_app/main.dart';
import 'sign_in_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    if (kLocalRemoteTest) {
      return const MainScreenContainer();
    }
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _Loading();
        }

        final User? user = snapshot.data;
        if (user == null) {
          return const SignInPage();
        }

        // Firebase says who this is; the API says whether they may use the app.
        return AccountGate(key: ValueKey(user.uid));
      },
    );
  }
}

enum _AccountState { checking, ready, needsVerification, notCaretaker, failed }

/// Sends a signed-in person on to the app once they have a Caretaker account,
/// finishing sign-up first if it isn't done.
class AccountGate extends StatefulWidget {
  const AccountGate({super.key});

  @override
  State<AccountGate> createState() => _AccountGateState();
}

class _AccountGateState extends State<AccountGate> {
  _AccountState _state = _AccountState.checking;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    setState(() => _state = _AccountState.checking);
    try {
      _show(await _resolve());
    } on ApiException catch (e) {
      _message = e.message;
      _show(_AccountState.failed);
    } catch (_) {
      _message = 'Check your internet connection, then try again.';
      _show(_AccountState.failed);
    }
  }

  Future<_AccountState> _resolve() async {
    final Account account;
    try {
      account = await CaretakerApi.instance.getAccount();
    } on ApiException catch (e) {
      if (e.code != 'account_required') {
        rethrow;
      }
      return _finishSignUp();
    }
    return account.isCaretaker
        ? _AccountState.ready
        : _AccountState.notCaretaker;
  }

  Future<_AccountState> _finishSignUp() async {
    final User user = FirebaseAuth.instance.currentUser!;
    await user.reload();
    if (!FirebaseAuth.instance.currentUser!.emailVerified) {
      return _AccountState.needsVerification;
    }

    // A token from before the email was verified would still say it wasn't.
    await ApiClient.instance.idToken(forceRefresh: true);
    await CaretakerApi.instance.createCaretakerAccount();
    return _AccountState.ready;
  }

  void _show(_AccountState state) {
    if (mounted) {
      setState(() => _state = state);
    }
  }

  Future<void> _resendEmail() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await FirebaseAuth.instance.currentUser!.sendEmailVerification();
      messenger.showSnackBar(
        const SnackBar(content: Text('Verification email sent.')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Please wait a moment, then try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_state) {
      case _AccountState.checking:
        return const _Loading();
      case _AccountState.ready:
        return const MainScreenContainer();
      case _AccountState.needsVerification:
        return _Notice(
          title: 'Check your email',
          message:
              'We sent a link to ${FirebaseAuth.instance.currentUser?.email}. '
              'Open it to verify your email, then come back here.',
          primaryLabel: "I've verified",
          onPrimary: _check,
          secondaryLabel: 'Send the email again',
          onSecondary: _resendEmail,
        );
      case _AccountState.notCaretaker:
        return const _Notice(
          title: 'This app is for Caretakers',
          message:
              'This email is registered as a Player. Sign in with a Caretaker '
              'account, or use abilityarcade.com to manage your Player account.',
        );
      case _AccountState.failed:
        return _Notice(
          title: "We couldn't load your account",
          message: _message,
          primaryLabel: 'Try again',
          onPrimary: _check,
        );
    }
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.title,
    required this.message,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String message;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(message, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              if (primaryLabel != null)
                ElevatedButton(
                  onPressed: onPrimary,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: xogoBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(primaryLabel!),
                ),
              if (secondaryLabel != null)
                TextButton(
                  onPressed: onSecondary,
                  child: Text(secondaryLabel!),
                ),
              TextButton(
                onPressed: () => FirebaseAuth.instance.signOut(),
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
