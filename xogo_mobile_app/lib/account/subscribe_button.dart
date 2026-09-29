import 'package:flutter/material.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/env/colors.dart';

class SubscribeButton extends StatelessWidget {
  const SubscribeButton({super.key});

  @override
  Widget build(BuildContext context) {
return ElevatedButton(
  style: ButtonStyle(
    backgroundColor: WidgetStateProperty.all(xogoBlue), // Corrected foreground color
    foregroundColor: WidgetStateProperty.all(Colors.white), // Corrected background color
  ),
  child: const Text('Subscribe to Client'),
  onPressed: () {
    showDialog(
      context: context,
      builder: (context) {
        return SubscribeDialog();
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

  Future<void> _subscribe() async {
    String email = _emailController.text.trim();

    setState(() {
      _errorMessage = '';

      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() {
          _errorMessage = 'You must be signed in to subscribe.';
        });
        return;
      }
    });

    // Validate email format
    if (!_validateEmail(email)) {
      setState(() {
        _errorMessage = 'Please enter a valid email address.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Check if email exists in client_accounts collection
      bool emailExists = await _checkEmailExists(email);

      if (!emailExists) {
        setState(() {
          _errorMessage = 'Email not found in client accounts.';
          _isLoading = false;
        });
        return;
      }

      // Check if the subscription already exists
      bool subscriptionExists = await _checkSubscriptionExists(email);
      if (subscriptionExists) {
        setState(() {
          _errorMessage = 'Subscription already exists for this client.';
          _isLoading = false;
        });
        return;
      }

      // Call the subscribeRequest Cloud Function
      await _callSubscribeRequestFunction(email);

      setState(() {
        _isLoading = false;
      });

      Navigator.of(context).pop(); // Close the dialog

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Subscription request sent successfully.')),
      );
    } catch (error) {
      setState(() {
        _errorMessage = 'An error occurred: $error';
        _isLoading = false;
      });
    }
  }

  bool _validateEmail(String email) {
    // Simple email validation
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  Future<bool> _checkEmailExists(String email) async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('client_accounts')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (error) {
      print('Error checking email existence: $error');
      rethrow;
    }
  }

 Future<bool> _checkSubscriptionExists(String email) async {
    try {
      // Get the current user (caretaker)
      User? user = FirebaseAuth.instance.currentUser;

      // Get client ID from client_accounts collection
      QuerySnapshot clientSnapshot = await FirebaseFirestore.instance
          .collection('client_accounts')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (clientSnapshot.docs.isEmpty) {
        return false; // Client not found
      }

      String clientId = clientSnapshot.docs.first.id;

      // Check if the subscription already exists
      QuerySnapshot subscriptionSnapshot = await FirebaseFirestore.instance
          .collection('subscriptions')
          .where('caretaker_id', isEqualTo: user!.uid)
          .where('client_id', isEqualTo: clientId)
          .limit(1)
          .get();

      return subscriptionSnapshot.docs.isNotEmpty;
    } catch (error) {
      print('Error checking subscription existence: $error');
      rethrow;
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
    rethrow;
  } catch (error) {
    print('Error calling subscribeRequest function: $error');
    rethrow;
  }
}


  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Subscribe to Client'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Enter the client\'s email address to subscribe:'),
          TextField(
            controller: _emailController,
            decoration: InputDecoration(
              hintText: 'Client\'s Email',
              errorText: _errorMessage.isNotEmpty ? _errorMessage : null,
            ),
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
      actions: [
        if (_isLoading)
          Center(child: CircularProgressIndicator())
        else ...[
          TextButton(
            child: Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          ElevatedButton(
            onPressed: _subscribe,
            child: Text('Subscribe'),
          ),
        ],
      ],
    );
  }
}
