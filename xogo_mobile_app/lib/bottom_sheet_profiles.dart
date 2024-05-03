import 'package:flutter/material.dart';
import 'database_helper.dart'; // Make sure this import is correct

class BottomSheetProfiles extends StatefulWidget {
  const BottomSheetProfiles({super.key});

  @override
  State<BottomSheetProfiles> createState() => _BottomSheetProfilesState();
}

class _BottomSheetProfilesState extends State<BottomSheetProfiles> {
  final TextEditingController _searchController = TextEditingController();
  List<String> profiles = [];
  List<String> filteredProfiles = [];
  bool isAscending = true;
  String? selectedProfile;  // Variable to store the currently selected profile

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterProfiles);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterProfiles);
    _searchController.dispose();
    super.dispose();
  }

  void _filterProfiles() {
    String searchQuery = _searchController.text.toLowerCase();
    setState(() {
      filteredProfiles = profiles.where((profile) => profile.toLowerCase().contains(searchQuery)).toList();
    });
  }

  void _sortProfiles() {
    setState(() {
      filteredProfiles.sort((a, b) => isAscending ? a.compareTo(b) : b.compareTo(a));
      isAscending = !isAscending;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.people_alt),
          onPressed: () async {
            // Fetch profiles each time before showing the bottom sheet
            profiles = await DatabaseHelper.instance.getProfiles();
            _filterProfiles(); // Ensure filteredProfiles is also updated

            showModalBottomSheet<void>(
              context: context,
              builder: (BuildContext context) {
                return StatefulBuilder(
                  builder: (BuildContext context, StateSetter setModalState) {
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  decoration: const InputDecoration(
                                    labelText: 'Search Profiles',
                                    suffixIcon: Icon(Icons.search),
                                  ),
                                  onChanged: (value) {
                                    setModalState(() {
                                      _filterProfiles();
                                    }); // Update UI in real-time as text changes
                                  },
                                ),
                              ),
                              IconButton(
                                icon: Icon(isAscending ? Icons.sort_by_alpha : Icons.sort_by_alpha_rounded),
                                onPressed: () {
                                  _sortProfiles();
                                  setModalState(() {}); // Also refresh the modal's state when sorting
                                },
                              ),
                            ],
                          ),
                        ),
                        Expanded(child: _buildProfilesList(context, setModalState)),
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
        if (selectedProfile != null) Text(selectedProfile!)  // Display the currently selected profile
      ],
    );
  }

  Widget _buildProfilesList(BuildContext context, StateSetter setModalState) {
    return Container(
      height: 400, // Total height of the bottom sheet
      color: const Color.fromARGB(255, 225, 245, 254), // Light background color for better visibility
      child: SingleChildScrollView(
        child: Column(
          children: List.generate(filteredProfiles.length, (index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent, // Button color
                  foregroundColor: Colors.white, // Text color
                  minimumSize: const Size.fromHeight(40), // Sets the minimum height of the button
                ),
                child: Text(filteredProfiles[index]), // Display profile name
                onPressed: () {
                  setState(() {
                    selectedProfile = filteredProfiles[index]; // Update the selected profile
                    Navigator.pop(context);  // Close the bottom sheet
                  });
                },
              ),
            );
          }),
        ),
      ),
    );
  }
}
