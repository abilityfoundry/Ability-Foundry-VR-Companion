import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/api/api_client.dart';
import 'package:xogo_mobile_app/api/caretaker_api.dart';

class SubscribeTextField extends StatefulWidget {
  const SubscribeTextField({super.key});

  @override
  _SubscribeTextFieldState createState() => _SubscribeTextFieldState();
}

class _SubscribeTextFieldState extends State<SubscribeTextField> {
  final TextEditingController _emailController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isTextFieldFocused = false;
  bool _isSubscribing = false;
  String _errorMessage = '';
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();

    // Listen to focus changes
    _focusNode.addListener(() {
      setState(() {
        _isTextFieldFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _subscribe() async {
    String email = _emailController.text.trim();
    setState(() {
      _errorMessage = '';
      _statusMessage = '';
    });

    if (email.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter an email address.';
      });
      return;
    }

    // Validate email format
    if (!_validateEmail(email)) {
      setState(() {
        _errorMessage = 'Please enter a valid email address.';
      });
      return;
    }

    setState(() {
      _isSubscribing = true;
    });

    try {
      await CaretakerApi.instance.requestPlayerLink(email);

      setState(() {
        _isSubscribing = false;
        _statusMessage =
            'Request sent. They will appear here once they approve it.';
        _emailController.clear();
      });
    } on ApiException catch (error) {
      setState(() {
        _errorMessage = error.message;
        _isSubscribing = false;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Check your internet connection, then try again.';
        _isSubscribing = false;
      });
    }
  }

  bool _validateEmail(String email) {
    // Simple email validation
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Explanation text when text field is focused
        if (_isTextFieldFocused)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Enter email address to receive messages from people you care for',
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ),
        // Text input field with search icon
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _emailController,
            focusNode: _focusNode,
            decoration: const InputDecoration(
              hintText: 'Add new connection by email',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.search),
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onSubmitted: (value) => _subscribe(),
          ),
        ),
        // Status and error messages
        if (_isSubscribing)
          Center(child: CircularProgressIndicator())
        else if (_errorMessage.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              _errorMessage,
              style: TextStyle(color: Colors.red),
            ),
          )
        else if (_statusMessage.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              _statusMessage,
              style: TextStyle(color: Colors.green),
            ),
          ),
      ],
    );
  }
}
