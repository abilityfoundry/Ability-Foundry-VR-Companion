import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:xogo_mobile_app/env/colors.dart';
import 'package:xogo_mobile_app/home_screen/connected_card.dart';
import 'package:xogo_mobile_app/account/subscribed_client_list.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  _AccountPageState createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _auth = FirebaseAuth.instance;
  User? user;

  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Caretaker data variables
  String? avatarUrl;
  String? nickname;

  // Shared BoxDecoration for containers
  final BoxDecoration _containerDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        spreadRadius: 2,
        blurRadius: 5,
        offset: const Offset(0, 3),
      ),
    ],
  );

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
      DocumentSnapshot caretakerDoc = await _firestore
          .collection('caretaker_accounts')
          .doc(user!.uid)
          .get();

      if (caretakerDoc.exists) {
        var data = caretakerDoc.data() as Map<String, dynamic>;

        setState(() {
          avatarUrl = data['avatar_url'] ?? '';
          nickname = data['nickname'] ?? '';
        });
      } else {
        // Document does not exist, initialize it
        await _firestore
            .collection('caretaker_accounts')
            .doc(user!.uid)
            .set({'email': user!.email});
        setState(() {
          avatarUrl = '';
          nickname = '';
        });
      }
    } catch (e) {
      print('Error fetching caretaker data: $e');
    }
  }

  // Update caretaker data
  void _updateCaretakerData(Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection('caretaker_accounts')
          .doc(user!.uid)
          .set(data, SetOptions(merge: true));
    } catch (e) {
      print('Error updating caretaker data: $e');
    }
  }

  // Edit nickname
  void _editNickname() async {
    String? updatedNickname = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        TextEditingController nicknameController =
            TextEditingController(text: nickname);

        return AlertDialog(
          title: Text('Edit Display Name'),
          content: TextField(
            controller: nicknameController,
            decoration: InputDecoration(hintText: 'Enter display name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(context, nicknameController.text.trim()),
              child: Text('Save'),
            ),
          ],
        );
      },
    );

    if (updatedNickname != null && updatedNickname.isNotEmpty) {
      setState(() {
        nickname = updatedNickname;
      });
      _updateCaretakerData({'nickname': updatedNickname});
    }
  }

  // Change avatar
  void _changeAvatar() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      String? oldAvatarUrl = avatarUrl;

      try {
        String fileName =
            '${user!.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        Reference storageRef = FirebaseStorage.instance.refFromURL(
            'gs://xogo-test.firebasestorage.app/avatars/${fileName}');

        File file = File(pickedFile.path);

        print('Uploading file: $fileName');
        UploadTask uploadTask = storageRef.putFile(file);

        // Wait for the upload to complete
        TaskSnapshot taskSnapshot = await uploadTask;

        print('Upload complete');

        // Get the download URL
        String downloadUrl = await taskSnapshot.ref.getDownloadURL();

        print('Download URL: $downloadUrl');

        setState(() {
          avatarUrl = downloadUrl;
        });

        _updateCaretakerData({'avatar_url': downloadUrl});

        // Delete old avatar
        if (oldAvatarUrl != null && oldAvatarUrl.isNotEmpty) {
          try {
            Reference oldAvatarRef =
                FirebaseStorage.instance.refFromURL(oldAvatarUrl);
            await oldAvatarRef.delete();
            print('Old avatar deleted successfully.');
          } catch (e) {
            print('Error deleting old avatar: $e');
          }
        }
      } on FirebaseException catch (e) {
        print('Error uploading avatar: $e');
      } catch (e) {
        print('Error uploading avatar: $e');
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
        await user?.delete();
        Navigator.pushReplacementNamed(context, '/sign-in');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete account: ${e.toString()}')),
        );
      }
    }
  }

  // Confirmation dialog
  Future<bool> _showConfirmationDialog(String title, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Confirm'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: xogoBlue,
        title: const Text(
          'Account',
          style: TextStyle(
              fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      backgroundColor: Colors.white, // Set Scaffold background color to white
      body: SingleChildScrollView(
        // Add scrolling if needed
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile avatar and information
            // User profile section
            SizedBox(
              height: 14,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Avatar
                GestureDetector(
                  onTap: _changeAvatar,
                  child: CircleAvatar(
                    radius: 40,
                    backgroundImage: avatarUrl != null && avatarUrl!.isNotEmpty
                        ? NetworkImage(avatarUrl!)
                        : null,
                    child: avatarUrl == null || avatarUrl!.isEmpty
                        ? Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.white,
                          )
                        : null,
                    backgroundColor: Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                // Nickname and Email
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: _editNickname,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                nickname != null && nickname!.isNotEmpty
                                    ? nickname!
                                    : 'Set Nickname',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.edit,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? 'Email Address',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color.fromARGB(255, 103, 103, 103),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // ConnectedCard
            const ConnectedCard(),
            const SizedBox(height: 16),
            // Subscribed Clients button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: _containerDecoration,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        FontAwesomeIcons.heart,
                        color: Colors.black54,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Connections',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  IconButton(
                    icon:
                        const Icon(Icons.chevron_right, color: Colors.black54),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const SubscribedClientsList()),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Sign Out button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: _containerDecoration,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.logout, color: Colors.black54),
                      SizedBox(width: 8),
                      Text(
                        'Sign out',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  IconButton(
                    icon:
                        const Icon(Icons.chevron_right, color: Colors.black54),
                    onPressed: _signOut,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Delete Account button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: _containerDecoration,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text(
                        'Delete Account',
                        style: TextStyle(fontSize: 16, color: Colors.red),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Colors.red),
                    onPressed: _deleteAccount,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
