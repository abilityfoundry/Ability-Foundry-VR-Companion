import 'package:flutter/material.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SubscribeTextField extends StatefulWidget {
  const SubscribeTextField({Key? key}) : super(key: key);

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

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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

  void _unfocusTextField() {
    FocusScope.of(context).unfocus();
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
      // Check if email exists in client_accounts collection
      bool emailExists = await _checkEmailExists(email);

      if (!emailExists) {
        setState(() {
          _errorMessage = 'Email not found in client accounts.';
          _isSubscribing = false;
        });
        return;
      }

      // Check if the subscription already exists
      bool subscriptionExists = await _checkSubscriptionExists(email);
      if (subscriptionExists) {
        setState(() {
          _errorMessage = 'Subscription already exists for this client.';
          _isSubscribing = false;
        });
        return;
      }

      // Call the subscribeRequest Cloud Function
      await _callSubscribeRequestFunction(email);

      setState(() {
        _isSubscribing = false;
        _statusMessage = 'Subscription request sent successfully.';
        _emailController.clear();
      });
    } catch (error) {
      setState(() {
        _errorMessage = 'An error occurred: $error';
        _isSubscribing = false;
      });
    }
  }

  bool _validateEmail(String email) {
    // Simple email validation
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  Future<bool> _checkEmailExists(String email) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('client_accounts')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (error) {
      print('Error checking email existence: $error');
      throw error;
    }
  }

  Future<bool> _checkSubscriptionExists(String email) async {
    try {
      // Get the current user (caretaker)
      User? user = _auth.currentUser;

      // Get client ID from client_accounts collection
      QuerySnapshot clientSnapshot = await _firestore
          .collection('client_accounts')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (clientSnapshot.docs.isEmpty) {
        return false; // Client not found
      }

      String clientId = clientSnapshot.docs.first.id;

      // Check if the subscription already exists
      QuerySnapshot subscriptionSnapshot = await _firestore
          .collection('subscriptions')
          .where('caretaker_id', isEqualTo: user!.uid)
          .where('client_id', isEqualTo: clientId)
          .limit(1)
          .get();

      return subscriptionSnapshot.docs.isNotEmpty;
    } catch (error) {
      print('Error checking subscription existence: $error');
      throw error;
    }
  }

  Future<void> _callSubscribeRequestFunction(String email) async {
    try {
      final callable = FirebaseFunctions.instance.httpsCallable(
        'subscribeRequest',
        options: HttpsCallableOptions(
          timeout: Duration(seconds: 30),
        ),
      );

      await callable.call(<String, dynamic>{
        'email': email,
      });
    } on FirebaseFunctionsException catch (error) {
      print('Cloud Function returned an error: ${error.code}');
      print('Message: ${error.message}');
      print('Details: ${error.details}');
      throw error;
    } catch (error) {
      print('Error calling subscribeRequest function: $error');
      throw error;
    }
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
            decoration: InputDecoration(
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
