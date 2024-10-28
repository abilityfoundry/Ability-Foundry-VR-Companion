import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/account/auth_page.dart';

class TopAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TopAppBar({super.key,required this.onItemTapped,});
    final Function(int) onItemTapped;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      title: Image.asset(
        'assets/images/Xogo-Logo-New-Colors.png',
        width: 70,
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.person),
          onPressed: () => onItemTapped(3),
          
        )
      ],
      automaticallyImplyLeading: false,
    );
  }

  @override
  Size get preferredSize =>
      const Size.fromHeight(kToolbarHeight); // default AppBar height
}
