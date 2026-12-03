import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/account/push_registration.dart';
import 'package:xogo_mobile_app/api/api_client.dart';
import 'package:xogo_mobile_app/api/avatar_view.dart';
import 'package:xogo_mobile_app/api/caretaker_api.dart';
import 'package:xogo_mobile_app/api/models.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';
import 'package:xogo_mobile_app/home_screen/connected_card.dart';
import 'package:xogo_mobile_app/account/subscribed_client_list.dart';
import 'package:image_picker/image_picker.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  _AccountPageState createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _auth = FirebaseAuth.instance;
  User? user;

  // Caretaker data variables
  Avatar? avatar;
  String? nickname;

  @override
  void initState() {
    super.initState();
    user = _auth.currentUser; // Get the current user
    if (user != null) {
      _fetchCaretakerData();
    }
  }

  // Fetch caretaker data
  void _fetchCaretakerData() async {
    try {
      final Account account = await CaretakerApi.instance.getAccount();
      if (!mounted) {
        return;
      }
      setState(() {
        avatar = account.avatar;
        nickname = account.displayName;
      });
    } catch (e) {
      print('Error fetching caretaker data: $e');
    }
  }

 void _changeAvatar() async {
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(source: ImageSource.gallery);

  if (pickedFile != null) {
    try {
      final Avatar? updated = await CaretakerApi.instance
          .setMyAvatarPhoto(await pickedFile.readAsBytes());

      setState(() {
        avatar = updated;
      });

      print('Avatar updated successfully.');
    } catch (e) {
      print('Error uploading avatar: $e');
      // Optionally show an error message to the user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading avatar. Please try again.')),
      );
    }
  } else {
    print('No image selected.');
  }
}


  // Sign out the user
  void _signOut() async {
    final confirm = await _showConfirmationDialog(
        'Sign Out', 'Are you sure you want to sign out?');
    if (confirm) {
      await PushRegistration.instance.stop();
      await _auth.signOut();
      Navigator.pushReplacementNamed(context, '/sign-in');
    }
  }

  // Delete the user account
  void _deleteAccount() async {
    final confirm = await _showConfirmationDialog('Delete Account',
        'Are you sure you want to delete your account? This action cannot be undone.');
    if (confirm) {
      try {
        // The API removes the account's data and its sign-in together.
        await PushRegistration.instance.stop();
        await ApiClient.instance.idToken(forceRefresh: true);
        await CaretakerApi.instance.deleteAccount();
        await _auth.signOut();
        Navigator.pushReplacementNamed(context, '/sign-in');
      } on ApiException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete account: ${e.toString()}')),
        );
      }
    }
  }

  // Confirmation dialog
  Future<bool> _showConfirmationDialog(String title, String message) async {
    return await showCupertinoDialog<bool>(
          context: context,
          builder: (dialogContext) => CupertinoAlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Confirm'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return AaPage(
      title: 'Account',
      children: [
        AaSection(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _changeAvatar,
                    child: AvatarView(avatar: avatar, radius: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (nickname != null && nickname!.isNotEmpty)
                          Text(
                            nickname!,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: AaColors.label.resolveFrom(context),
                            ),
                          ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? 'Email Address',
                          style: TextStyle(
                            fontSize: 15,
                            color: AaColors.secondaryLabel.resolveFrom(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const AaSection(children: [ConnectedCard()]),
        AaSection(
          children: [
            AaRow(
              leading: const AaIconTile(CupertinoIcons.heart),
              title: 'Connections',
              onTap: () {
                Navigator.push(
                  context,
                  CupertinoPageRoute(builder: (context) => const SubscribedClientsList()),
                );
              },
            ),
            AaRow(
              leading: const AaIconTile(CupertinoIcons.square_arrow_right),
              title: 'Sign out',
              onTap: _signOut,
            ),
          ],
        ),
        AaSection(
          children: [
            AaRow(
              title: 'Delete Account',
              destructive: true,
              onTap: _deleteAccount,
            ),
          ],
        ),
      ],
    );
  }
}
