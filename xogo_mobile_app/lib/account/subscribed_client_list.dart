import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/account/subscribe_button.dart'; // Import SubscribeButton

class SubscribedClientsList extends StatefulWidget {
  const SubscribedClientsList({super.key});

  @override
  _SubscribedClientsListState createState() => _SubscribedClientsListState();
}

class _SubscribedClientsListState extends State<SubscribedClientsList> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late User _currentUser;
  bool _isLoading = true;
  List<Map<String, dynamic>> _clients = [];
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchSubscribedClients();
  }

  Future<void> _fetchSubscribedClients() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Get the current authenticated user
      _currentUser = _auth.currentUser!;

      // Fetch subscriptions where caretaker_id == current user's UID
      QuerySnapshot subscriptionsSnapshot = await _firestore
          .collection('subscriptions')
          .where('caretaker_id', isEqualTo: _currentUser.uid)
          .get();

      if (subscriptionsSnapshot.docs.isEmpty) {
        setState(() {
          _clients = [];
          _isLoading = false;
        });
        return;
      }

      // Map subscription documents to client IDs and subscription IDs
      List<Map<String, String>> subscriptions = subscriptionsSnapshot.docs.map((doc) {
        return {
          'client_id': doc['client_id'] as String,
          'subscription_id': doc.id,
        };
      }).toList();

      // Extract client IDs
      List<String> clientIds = subscriptions.map((sub) => sub['client_id']!).toList();

      // Handle Firestore's 'whereIn' limit of 10 items
      List<Map<String, dynamic>> clientsData = [];
      int batchSize = 10;
      for (int i = 0; i < clientIds.length; i += batchSize) {
        List<String> batch = clientIds.sublist(
          i,
          i + batchSize > clientIds.length ? clientIds.length : i + batchSize,
        );

        QuerySnapshot clientsSnapshot = await _firestore
            .collection('client_accounts')
            .where(FieldPath.documentId, whereIn: batch)
            .get();

        clientsData.addAll(clientsSnapshot.docs.map((doc) {
          return {
            'client_id': doc.id,
            'email': doc['email'],
            'nickname': doc['nickname'] ?? '',
            // Include the subscription ID for unsubscribing
            'subscription_id': subscriptions.firstWhere((sub) => sub['client_id'] == doc.id)['subscription_id'],
          };
        }).toList());
      }

      setState(() {
        _clients = clientsData;
        _isLoading = false;
      });
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = 'Authentication error: ${e.message}';
        _isLoading = false;
      });
    } on FirebaseException catch (e) {
      setState(() {
        _errorMessage = 'Database error: ${e.message}';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'An unexpected error occurred: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _unsubscribe(String subscriptionId) async {
    try {
      await _firestore.collection('subscriptions').doc(subscriptionId).delete();
      // Refresh the list after unsubscribing
      await _fetchSubscribedClients();
    } on FirebaseException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error unsubscribing: ${e.message}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An unexpected error occurred: $e')),
      );
    }
  }

  void _confirmUnsubscribe(String clientEmail, String subscriptionId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Unsubscribe'),
          content: Text('Are you sure you want to unsubscribe from $clientEmail?'),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            ElevatedButton(
              child: Text('Yes'),
              onPressed: () async {
                Navigator.of(context).pop(); // Close the dialog
                await _unsubscribe(subscriptionId);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscribed Clients'),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _errorMessage.isNotEmpty
                    ? Center(child: Text(_errorMessage))
                    : _clients.isEmpty
                        ? Center(child: Text('No subscribed clients found.'))
                        : ListView.builder(
                            itemCount: _clients.length,
                            itemBuilder: (context, index) {
                              final client = _clients[index];
                              return ListTile(
                                leading: Icon(Icons.person),
                                title: Text(client['nickname'].isNotEmpty
                                    ? client['nickname']
                                    : client['email']),
                                subtitle: client['nickname'].isNotEmpty
                                    ? Text(client['email'])
                                    : null,
                                trailing: IconButton(
                                  icon: Icon(Icons.remove_circle, color: Colors.red),
                                  onPressed: () {
                                    _confirmUnsubscribe(client['email'], client['subscription_id']);
                                  },
                                ),
                              );
                            },
                          ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SubscribeButton(), // Add the SubscribeButton here
          ),
        ],
      ),
    );
  }
}
