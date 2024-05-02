import 'package:flutter/material.dart';
import 'database_helper.dart'; // Ensure this import points to where your DatabaseHelper class is defined

class ProfilesListPage extends StatefulWidget {
  @override
  _ProfilesListPageState createState() => _ProfilesListPageState();
}

class _ProfilesListPageState extends State<ProfilesListPage> {
  late Future<List<String>> _profileNames;

  @override
  void initState() {
    super.initState();
    _profileNames = DatabaseHelper.instance.getProfiles();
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
          trailing: Icon(Icons.person),
        );
      },
    );
  }
}
