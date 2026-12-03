import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/home_screen/caretaker_tasks_list.dart';
import 'package:xogo_mobile_app/local_remote_test.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onItemTapped,
    required this.showcaseKey,
    required this.connectDeviceShowcaseKey,
  });

  final Function(int) onItemTapped;
  final GlobalKey showcaseKey;
  final GlobalKey connectDeviceShowcaseKey;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<CaretakerTasksListState> _tasks = GlobalKey<CaretakerTasksListState>();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final User? user = snapshot.data;
        final bool signedIn = user != null && !kLocalRemoteTest;
        return AaPage(
          title: 'Home',
          leading: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Image.asset('assets/images/ability_arcade_logo.png', height: 26),
          ),
          trailing: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () => widget.onItemTapped(2),
            child: Icon(CupertinoIcons.person_crop_circle,
                size: 28, color: AaColors.accent.resolveFrom(context)),
          ),
          onRefresh: signedIn ? () => _tasks.currentState?.reload() ?? Future.value() : null,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                'Hi, ${user?.email ?? 'Please Sign In'}',
                style: TextStyle(fontSize: 15, color: AaColors.secondaryLabel.resolveFrom(context)),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (snapshot.connectionState == ConnectionState.waiting)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CupertinoActivityIndicator()),
              )
            else if (signedIn)
              CaretakerTasksList(key: _tasks)
            else
              AaEmptyState(
                image: Image.asset('assets/images/nothing-todo.png', width: 180),
                message: 'Login to view the tasks',
                actionLabel: 'Login or Sign Up',
                onAction: () => widget.onItemTapped(2),
              ),
          ],
        );
      },
    );
  }
}
