import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/api/api_client.dart';
import 'package:xogo_mobile_app/api/caretaker_api.dart';
import 'package:xogo_mobile_app/env/colors.dart';

class SubscribeButton extends StatelessWidget {
  const SubscribeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(xogoBlue),
        foregroundColor: WidgetStateProperty.all(Colors.white),
      ),
      child: const Text('Connect to a Player'),
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) {
            return const SubscribeDialog();
          },
        );
      },
    );
  }
}

class SubscribeDialog extends StatefulWidget {
  const SubscribeDialog({super.key});

  @override
  _SubscribeDialogState createState() => _SubscribeDialogState();
}

class _SubscribeDialogState extends State<SubscribeDialog> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _subscribe() async {
    String email = _emailController.text.trim();

    // Validate email format
    if (!_validateEmail(email)) {
      setState(() {
        _errorMessage = 'Please enter a valid email address.';
      });
      return;
    }

    setState(() {
      _errorMessage = '';
      _isLoading = true;
    });

    try {
      await CaretakerApi.instance.requestPlayerLink(email);

      if (!mounted) {
        return;
      }
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(
          content:
              Text('Request sent. They will appear once they approve it.'),
        ),
      );
    } on ApiException catch (error) {
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Check your internet connection, then try again.';
        _isLoading = false;
      });
    }
  }

  bool _validateEmail(String email) {
    // Simple email validation
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Connect to a Player'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Enter the Player's email address:"),
          TextField(
            controller: _emailController,
            decoration: InputDecoration(
              hintText: "Player's email",
              errorText: _errorMessage.isNotEmpty ? _errorMessage : null,
            ),
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
      actions: [
        if (_isLoading)
          const Center(child: CircularProgressIndicator())
        else ...[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          ElevatedButton(
            onPressed: _subscribe,
            child: const Text('Send request'),
          ),
        ],
      ],
    );
  }
}
