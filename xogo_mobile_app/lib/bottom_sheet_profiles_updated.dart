import 'package:flutter/cupertino.dart';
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
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text('Confirm Profile Switch'),
          content: Text('Are you sure you want to switch to profile "$profile"?'),
          actions: <Widget>[
            CupertinoDialogAction(
              child: Text('Cancel'),
              isDestructiveAction: true,
              onPressed: () {
                Navigator.of(context).pop();  // Close the dialog only
              },
            ),
            CupertinoDialogAction(
              child: Text('Confirm'),
              isDefaultAction: true,
              onPressed: () {
                Navigator.of(context).pop();  // Close the dialog
                //gameData.currentProfiles = profile; // Update the current profile
                //gameData.notifyListeners(); // Notify that the current profile has changed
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(gameData.currentProfile),
        CupertinoButton(
          child: const Icon(CupertinoIcons.person_2_alt, color: Colors.black,),
          onPressed: () => showCupertinoModalPopup<void>(
            context: context,
            builder: (BuildContext context) {
              return StatefulBuilder(
                builder: (BuildContext context, StateSetter setModalState) {
                  return Container(
                    height: MediaQuery.of(context).size.height * 0.5,
                    color: CupertinoColors.systemBackground.resolveFrom(context),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: CupertinoTextField(
                                  controller: _searchController,
                                  placeholder: 'Search Profiles',
                                  prefix: const Icon(CupertinoIcons.search),
                                  onChanged: (value) => setModalState(() {
                                    _filterProfiles();
                                  }),
                                ),
                              ),
                              CupertinoButton(
                                child: Icon(isAscending ? CupertinoIcons.sort_up : CupertinoIcons.sort_down),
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
                    ),
                  );
                },
              );
            },
          ),
        ),
         // Display the currently selected profile
      ],
    );
  }

Widget _buildProfilesList(BuildContext context, StateSetter setModalState, GameData gameData) {
  return Container(
    color: const Color.fromARGB(255, 225, 245, 254),
    child: ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero, // Remove padding from ListView
      itemCount: filteredProfiles.length,
      itemBuilder: (context, index) {
        bool isCurrentProfile = filteredProfiles[index] == gameData.currentProfile;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: CupertinoButton(
            color: isCurrentProfile ? CupertinoColors.systemGrey : CupertinoColors.activeBlue,
            disabledColor: CupertinoColors.systemGrey4,
            pressedOpacity: 0.8,
            borderRadius: BorderRadius.circular(8.0),
            onPressed: isCurrentProfile
                ? null
                : () => _confirmProfileChange(context, gameData, filteredProfiles[index]),
            child: Text(
              filteredProfiles[index],
              style: TextStyle(
                color: CupertinoColors.white,
              ),
            ),
          ),
        );
      },
    ),
  );
}

}
