import 'dart:convert';
import 'dart:io';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
// Remove direct Firebase Storage import
// import 'package:firebase_storage/firebase_storage.dart';
import 'package:xogo_mobile_app/env/colors.dart';

class ClientInfoBottomSheet extends StatefulWidget {
  final String clientId;

  const ClientInfoBottomSheet({Key? key, required this.clientId})
      : super(key: key);

  @override
  _ClientInfoBottomSheetState createState() => _ClientInfoBottomSheetState();
}

class _ClientInfoBottomSheetState extends State<ClientInfoBottomSheet> {
  // Controllers for editable fields
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  // Client data variables
  String? avatarUrl;
  String? displayAvatarUrl; // This will be used to display the avatar with a timestamp
  String? email;
  String? nickname;
  String? dateOfBirth;
  String? gender;
  String? description;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchClientData();
  }

  @override
  void dispose() {
    _dobController.dispose();
    _genderController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _fetchClientData() async {
    try {
      DocumentSnapshot clientDoc = await FirebaseFirestore.instance
          .collection('client_accounts')
          .doc(widget.clientId)
          .get();

      if (clientDoc.exists) {
        var data = clientDoc.data() as Map<String, dynamic>;

        setState(() {
          email = data['email'] ?? '';
          nickname = data['nickname'] ?? '';
          dateOfBirth = data['date_of_birth'] ?? '';
          gender = data['gender'] ?? '';
          description = data['description'] ?? '';
          avatarUrl = data['avatar_url'] ?? '';

          _dobController.text = dateOfBirth ?? '';
          _genderController.text = gender ?? '';
          _descriptionController.text = description ?? '';

          // Update displayAvatarUrl with timestamp
          if (avatarUrl != null && avatarUrl!.isNotEmpty) {
            displayAvatarUrl = _appendTimestampToUrl(avatarUrl!);
          } else {
            displayAvatarUrl = null;
          }
        });
      }
    } catch (e) {
      print('Error fetching client data: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _updateClientData(Map<String, dynamic> data) async {
    try {
      await FirebaseFirestore.instance
          .collection('client_accounts')
          .doc(widget.clientId)
          .update(data);
    } catch (e) {
      print('Error updating client data: $e');
    }
  }

  void _editNickname() async {
    String? updatedNickname = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        TextEditingController nicknameController =
            TextEditingController(text: nickname);

        return AlertDialog(
          title: Text('Edit Nickname'),
          content: TextField(
            controller: nicknameController,
            decoration: InputDecoration(hintText: 'Enter nickname'),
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
      _updateClientData({'nickname': updatedNickname});
    }
  }

  void _editDateOfBirth() async {
    DateTime initialDate = DateTime.now();
    if (dateOfBirth != null && dateOfBirth!.isNotEmpty) {
      try {
        List<String> parts = dateOfBirth!.split('/');
        int month = int.parse(parts[0]);
        int day = int.parse(parts[1]);
        int year = int.parse(parts[2]);
        initialDate = DateTime(year, month, day);
      } catch (e) {
        print('Error parsing date: $e');
      }
    }

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      String formattedDate =
          '${pickedDate.month}/${pickedDate.day}/${pickedDate.year}';
      setState(() {
        dateOfBirth = formattedDate;
        _dobController.text = formattedDate;
      });
      _updateClientData({'date_of_birth': formattedDate});
    }
  }

  void _editGender() async {
    String? selectedGender = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: Text('Select Gender'),
          children: <Widget>[
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 'Male'),
              child: Text('Male'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 'Female'),
              child: Text('Female'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 'Prefer not to say'),
              child: Text('Prefer not to say'),
            ),
          ],
        );
      },
    );

    if (selectedGender != null) {
      setState(() {
        gender = selectedGender;
        _genderController.text = selectedGender;
      });
      _updateClientData({'gender': selectedGender});
    }
  }

  void _editDescription() async {
    String? updatedDescription = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        TextEditingController descriptionController =
            TextEditingController(text: description);

        return AlertDialog(
          title: Text('Edit Profile & Notes'),
          content: TextField(
            controller: descriptionController,
            maxLines: 4,
            decoration: InputDecoration(hintText: 'Enter profile and notes'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(context, descriptionController.text.trim()),
              child: Text('Save'),
            ),
          ],
        );
      },
    );

    if (updatedDescription != null) {
      setState(() {
        description = updatedDescription;
        _descriptionController.text = updatedDescription;
      });
      _updateClientData({'description': updatedDescription});
    }
  }

  void _changeAvatar() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      try {
        // Read the file as bytes
        File file = File(pickedFile.path);
        List<int> imageBytes = await file.readAsBytes();
        String base64Image = base64Encode(imageBytes);

        // Call the Cloud Function
        final HttpsCallable changeClientAvatar =
            FirebaseFunctions.instance.httpsCallable('changeClientAvatar');

        final result = await changeClientAvatar.call(<String, dynamic>{
          'clientUid': widget.clientId,
          'base64Image': base64Image,
        });

        String downloadUrl = result.data['avatarUrl'];

        setState(() {
          avatarUrl = downloadUrl;
          // Update displayAvatarUrl with a new timestamp to force reload
          displayAvatarUrl = _appendTimestampToUrl(avatarUrl!);
        });

        // Update the avatar_url in Firestore
        _updateClientData({'avatar_url': downloadUrl});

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

  // Helper function to append timestamp to URL
  String _appendTimestampToUrl(String url) {
    String separator = url.contains('?') ? '&' : '?';
    return '$url${separator}ts=${DateTime.now().millisecondsSinceEpoch}';
  }

  String? _calculateAge(String? dateOfBirth) {
    if (dateOfBirth != null && dateOfBirth.isNotEmpty) {
      try {
        List<String> parts = dateOfBirth.split('/');
        int month = int.parse(parts[0]);
        int day = int.parse(parts[1]);
        int year = int.parse(parts[2]);

        DateTime birthDate = DateTime(year, month, day);
        DateTime today = DateTime.now();

        int age = today.year - birthDate.year;
        if (today.month < birthDate.month ||
            (today.month == birthDate.month && today.day < birthDate.day)) {
          age--;
        }
        return age.toString();
      } catch (e) {
        print('Error calculating age: $e');
        return 'N/A';
      }
    } else {
      return 'N/A';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white, // Set background color to white
      padding: EdgeInsets.symmetric(
          horizontal: 25.0, vertical: 20), // Add horizontal padding
      child: isLoading
          ? Container(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // First Row: Avatar, Nickname, Email
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: _changeAvatar,
                        child: CircleAvatar(
                          radius: 40,
                          backgroundImage: displayAvatarUrl != null &&
                                  displayAvatarUrl!.isNotEmpty
                              ? NetworkImage(displayAvatarUrl!)
                              : AssetImage('assets/images/profile.png')
                                  as ImageProvider,
                        ),
                      ),
                      SizedBox(width: 16),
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
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.edit,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              email ?? '',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Divider(),
                  SizedBox(height: 8),
                  // Second Row: Date of Birth, Age, Gender
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _editDateOfBirth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Date of Birth',
                                    style: TextStyle(
                                        fontSize: 16, color: Colors.black54),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.edit,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              Text(
                                dateOfBirth != null && dateOfBirth!.isNotEmpty
                                    ? dateOfBirth!
                                    : 'Not set',
                                style: TextStyle(
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Age',
                              style: TextStyle(
                                  fontSize: 16, color: Colors.black54),
                            ),
                            SizedBox(height: 4),
                            Text(
                              _calculateAge(dateOfBirth) ?? 'N/A',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: _editGender,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Text(
                                    'Gender',
                                    style: TextStyle(
                                        fontSize: 16, color: Colors.black54),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.edit,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              Text(
                                gender != null && gender!.isNotEmpty
                                    ? gender!
                                    : 'Not set',
                                style: TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Divider(),
                  SizedBox(height: 8),
                  // Third Row: Description
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: _editDescription,
                        child: Row(
                          children: [
                            Text(
                              'Profile & Notes',
                              style: TextStyle(
                                  fontSize: 16, color: Colors.black54),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.edit,
                              size: 16,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: _editDescription,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 4.0),
                          child: Text(
                            description != null && description!.isNotEmpty
                                ? description!
                                : 'Not set',
                            style: const TextStyle(
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: xogoBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      child: const Text(
                        "Got it",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
    );
  }
}
