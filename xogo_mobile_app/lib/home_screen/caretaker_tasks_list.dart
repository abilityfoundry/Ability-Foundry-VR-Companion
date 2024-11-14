import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/account/subscribe_button.dart';
import 'package:xogo_mobile_app/home_screen/client_card.dart';

class CaretakerTasksList extends StatelessWidget {
  const CaretakerTasksList({super.key});

  @override
  Widget build(BuildContext context) {
    final String caretakerId = FirebaseAuth.instance.currentUser!.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('subscriptions')
          .where('caretaker_id', isEqualTo: caretakerId)
          .snapshots(),
      builder: (context, subscriptionSnapshot) {
        if (subscriptionSnapshot.hasError) {
          return Center(child: Text('Error: ${subscriptionSnapshot.error}'));
        }
        if (subscriptionSnapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        final subscriptions = subscriptionSnapshot.data?.docs ?? [];

        if (subscriptions.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize:
                  MainAxisSize.min, // Centers the column content vertically
              children: [
                Image.asset(
                  'assets/images/nothing-todo.png',
                  width: 200,
                ),
                const Text('Link to a profile to see the task'),
                const SubscribeButton(),
              ],
            ),
          );
        }

        List<String> clientIds =
            subscriptions.map((doc) => doc['client_id'] as String).toList();

        // Handle Firestore's 'whereIn' limit of 10 items
        return FutureBuilder<List<ClientCard>>(
          future: _buildClientCards(clientIds),
          builder: (context, clientCardsSnapshot) {
            if (clientCardsSnapshot.hasError) {
              return Center(child: Text('Error: ${clientCardsSnapshot.error}'));
            }
            if (clientCardsSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            List<ClientCard> clientCards = clientCardsSnapshot.data ?? [];

            return ListView(
              children: clientCards,
              padding: EdgeInsets.all(0),
            );
          },
        );
      },
    );
  }

  Future<List<ClientCard>> _buildClientCards(List<String> clientIds) async {
    List<ClientCard> clientCards = [];
    final int batchSize = 10;

    for (int i = 0; i < clientIds.length; i += batchSize) {
      List<String> batch = clientIds.sublist(
        i,
        i + batchSize > clientIds.length ? clientIds.length : i + batchSize,
      );

      QuerySnapshot clientSnapshot = await FirebaseFirestore.instance
          .collection('client_accounts')
          .where(FieldPath.documentId, whereIn: batch)
          .get();

      for (var doc in clientSnapshot.docs) {
        String clientId = doc.id;
        String clientEmail = doc['email'] ?? 'No Email';

        clientCards.add(ClientCard(
          clientId: clientId,
          clientEmail: clientEmail,
        ));
      }
    }

    return clientCards;
  }
}
