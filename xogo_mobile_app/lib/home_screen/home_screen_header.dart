import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreenHeader extends StatelessWidget {
  const HomeScreenHeader({
    super.key,
    required this.onItemTapped,
    required this.showcaseKey,
  });

  final Function(int) onItemTapped;
  final GlobalKey showcaseKey;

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
            'assets/images/Xogo-Logo-New-Colors.png',
            width: 100,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'Hi, $userName',
                    style: const TextStyle(color: Colors.black, fontSize: 18),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.menu, color: Colors.black),
                  onPressed: () => onItemTapped(2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
