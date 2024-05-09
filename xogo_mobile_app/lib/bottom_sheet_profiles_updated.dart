import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';  // Import the TCP client

class BottomSheetProfilesUpdated extends StatefulWidget {
  final TcpClientHelper tcpClient;  // Add tcpClient as a parameter

  const BottomSheetProfilesUpdated({super.key, required this.tcpClient});

  @override
  State<BottomSheetProfilesUpdated> createState() => _BottomSheetProfilesState();
}

class _BottomSheetProfilesState extends State<BottomSheetProfilesUpdated> {
  final TextEditingController _searchController = TextEditingController();
  List<String> profiles = [];
  List<String> filteredProfiles = [];
  bool isAscending = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterProfiles);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          profiles = List.from(Provider.of<GameData>(context, listen: false).profiles);
          filteredProfiles = List.from(profiles);
        });
      }
    });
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

  void _confirmProfileChange(BuildContext context, GameData gameData, String profile) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirm Profile Switch'),
          content: Text('Are you sure you want to switch to profile "$profile"?'),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();  // Close the dialog only
              },
            ),
            TextButton(
              child: Text('Confirm'),
              onPressed: () {
                Navigator.of(context).pop();  // Close the dialog
                gameData.currentProfiles = profile; // Update the current profile
                gameData.notifyListeners(); // Notify that the current profile has changed
                Navigator.pop(context); // Close the bottom sheet
                widget.tcpClient.sendProfileSwitchCommand(profile);  // Send the TCP command
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.people_alt),
          onPressed: () => showModalBottomSheet<void>(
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
                                onChanged: (value) => setModalState(() {
                                  _filterProfiles();
                                }),
                              ),
                            ),
                            IconButton(
                              icon: Icon(isAscending ? Icons.sort_by_alpha : Icons.sort_by_alpha_rounded),
                              onPressed: () {
                                _sortProfiles();
                                setModalState(() {});
                              },
                            ),
                          ],
                        ),
                      ),
                      Expanded(child: _buildProfilesList(context, setModalState, gameData)),
                    ],
                  );
                },
              );
            },
          ),
        ),
        Text(gameData.currentProfiles) // Display the currently selected profile
      ],
    );
  }

  Widget _buildProfilesList(BuildContext context, StateSetter setModalState, GameData gameData) {
    return Container(
      height: 400,
      color: const Color.fromARGB(255, 225, 245, 254),
      child: SingleChildScrollView(
        child: Column(
          children: List.generate(filteredProfiles.length, (index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical:10),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(40),
                ),
                child: Text(filteredProfiles[index]),
                onPressed: () => _confirmProfileChange(context, gameData, filteredProfiles[index]),
              ),
            );
          }),
        ),
      ),
    );
  }
}
