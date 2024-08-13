import 'package:flutter/material.dart';
import '.database_helper.dart'; // Ensure this import points to where your DatabaseHelper class is defined

class ProfilesListPage extends StatefulWidget {
  @override
  _ProfilesListPageState createState() => _ProfilesListPageState();
}

class _ProfilesListPageState extends State<ProfilesListPage> {
  late Future<List<String>> _profileNames;

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  void _loadProfiles() {
    setState(() {
          _profileNames = DatabaseHelper.instance.getProfiles();
    });

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Profiles"),
      ),
      body: FutureBuilder<List<String>>(
        future: _profileNames,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }
            return _buildProfilesList(snapshot.data ?? []);
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  Widget _buildProfilesList(List<String> profiles) {
    return ListView.builder(
      itemCount: profiles.length,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(profiles[index]),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.delete),
                onPressed: () {
                  _deleteProfile(profiles[index]);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _deleteProfile(String name) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Profile'),
          content: Text('Are you sure you want to delete this profile?'),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Delete'),
              onPressed: () async {
                await DatabaseHelper.instance.deleteProfile(name);
                Navigator.of(context).pop(); // Close the dialog
                _loadProfiles(); // Refresh the list
              },
            ),
          ],
        );
      },
    );
  }
}
