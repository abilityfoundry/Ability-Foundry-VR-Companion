import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/env/colors.dart';
import 'package:xogo_mobile_app/home_screen/client_info_bottom_sheet.dart';
import 'subscribe_text_field.dart'; // Import the new widget

class SubscribedClientsList extends StatefulWidget {
  const SubscribedClientsList({super.key});

  @override
  _SubscribedClientsListState createState() => _SubscribedClientsListState();
}

class _SubscribedClientsListState extends State<SubscribedClientsList> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late User _currentUser;
  bool _isLoadingClients = true;
  String _errorMessageClients = '';
  List<Map<String, dynamic>> _clients = [];

  @override
  void initState() {
    super.initState();
    _fetchSubscribedClients();
  }

  Future<void> _fetchSubscribedClients() async {
    setState(() {
      _isLoadingClients = true;
      _errorMessageClients = '';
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
          _isLoadingClients = false;
        });
        return;
      }

      // Map subscription documents to client IDs and subscription IDs
      List<Map<String, String>> subscriptions =
          subscriptionsSnapshot.docs.map((doc) {
        return {
          'client_id': doc['client_id'] as String,
          'subscription_id': doc.id,
        };
      }).toList();

      // Extract client IDs
      List<String> clientIds =
          subscriptions.map((sub) => sub['client_id']!).toList();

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
          final data = doc.data() as Map<String, dynamic>;
          return {
            'client_id': doc.id,
            'email': doc['email'],
            'nickname': doc['nickname'] ?? '',
            'avatar_url': data.containsKey('avatar_url') ? data['avatar_url'] : '',
            // Include the subscription ID for unsubscribing
            'subscription_id': subscriptions.firstWhere(
                (sub) => sub['client_id'] == doc.id)['subscription_id']!,
          };
        }).toList());
      }

      setState(() {
        _clients = clientsData;
        _isLoadingClients = false;
      });
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessageClients = 'Authentication error: ${e.message}';
        _isLoadingClients = false;
      });
    } on FirebaseException catch (e) {
      setState(() {
        _errorMessageClients = 'Database error: ${e.message}';
        _isLoadingClients = false;
      });
    } catch (e) {
      setState(() {
        _errorMessageClients = 'An unexpected error occurred: $e';
        _isLoadingClients = false;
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
          title: const Text('Unsubscribe'),
          content:
              Text('Are you sure you want to unsubscribe from $clientEmail?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            ElevatedButton(
              child: const Text('Yes',style: TextStyle(color: Colors.red),),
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

  void _unfocusTextField() {
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {

    
    return GestureDetector(
      onTap: _unfocusTextField,
      behavior: HitTestBehavior.deferToChild, // Updated behavior
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: xogoBlue,
          title: const Text(
            'Connections',
            style: TextStyle(
                fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          centerTitle: true,
        ),
            backgroundColor: Colors.white, // Set Scaffold background color to white
        body: Column(
          children: [
            // Use the new SubscribeTextField widget
            SubscribeTextField(),
            const SizedBox(height: 16),
            const Text(
              "Added Connections",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: _isLoadingClients
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessageClients.isNotEmpty
                      ? Center(child: Text(_errorMessageClients))
                      : _clients.isEmpty
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/nothing-todo.png',
                                  width: 200,
                                ),
                                const Center(
                                    child:
                                        Text('No subscribed clients found.')),
                              ],
                            )
                          : ListView.builder(
                              itemCount: _clients.length,
                              itemBuilder: (context, index) {
                                final client = _clients[index];
                                return ListTile(
                                  leading: GestureDetector(
                                    onTap: () {
                                      // Show the ClientInfoBottomSheet for this client
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(20),
                                          ),
                                        ),
                                        builder: (context) =>
                                            ClientInfoBottomSheet(
                                          clientId: client['client_id'],
                                        ),
                                      );
                                    },
                                    child: CircleAvatar(
                                      radius: 28,
                                      backgroundImage: client['avatar_url'] !=
                                                  null &&
                                              client['avatar_url'].isNotEmpty
                                          ? NetworkImage(client['avatar_url'])
                                          : const AssetImage(
                                                  'assets/images/profile.png')
                                              as ImageProvider,
                                    ),
                                  ),
                                  title: Text(client['nickname'].isNotEmpty
                                      ? client['nickname']
                                      : client['email']),
                                  subtitle: client['nickname'].isNotEmpty
                                      ? Text(client['email'])
                                      : null,
                                  trailing: TextButton(
                                    style: TextButton.styleFrom(
                                      backgroundColor:
                                          Colors.grey[300], // Gray background
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    onPressed: () {
                                      _confirmUnsubscribe(client['email'],
                                          client['subscription_id']);
                                    },
                                    child: const Text(
                                      'Remove',
                                      style: TextStyle(
                                        color: Colors.black, // Black text
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
