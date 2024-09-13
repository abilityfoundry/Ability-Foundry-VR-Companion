import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreenHeader extends StatelessWidget {
  const HomeScreenHeader({
    super.key,required this.onItemTapped,
  });

    final Function(int) onItemTapped;

  @override
  Widget build(BuildContext context) {
    // Get the current user
    User? user = FirebaseAuth.instance.currentUser;
    
    // Get the display name or a default name if it's null
    String userName = user?.email ?? 'Please Sign In';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset(
            'assets/images/xogo-logo.png',
            width: 100,
          ),
          Row(
            children: [
              Text(
                'Hi, $userName',
                style: TextStyle(color: Colors.black, fontSize: 18),
              ),
              SizedBox(width: 10),
                IconButton(
                icon: Icon(Icons.menu, color: Colors.black),
                onPressed: () {
                 onItemTapped(3);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
