import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/account/firestore_service.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class SwitchProfileButton extends StatefulWidget {
  const SwitchProfileButton({super.key});

  @override
  State<SwitchProfileButton> createState() => _BottomSheetProfilesState();
}

class _BottomSheetProfilesState extends State<SwitchProfileButton> {
  final TextEditingController _searchController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();

  List<String> profiles = [];
  List<String> filteredProfiles = [];
  bool isAscending = true;
  OverlayEntry? _overlayEntry;
  bool _isDarkMode = false;
  String _colorBlindOption = 'Normal';
  TcpClientHelper? tcpClient;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterProfiles);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          profiles =
              List.from(Provider.of<GameData>(context, listen: false).profiles);
          tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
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
      filteredProfiles = profiles
          .where((profile) => profile.toLowerCase().contains(searchQuery))
          .toList();
    });
  }

  void _sortProfiles() {
    setState(() {
      filteredProfiles
          .sort((a, b) => isAscending ? a.compareTo(b) : b.compareTo(a));
      isAscending = !isAscending;
    });
  }

  void _confirmProfileChange(
      BuildContext context, GameData gameData, String profile) {
    _removeOverlay();
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text('Confirm Profile Switch'),
          content:
              Text('Are you sure you want to switch to profile "$profile"?'),
          actions: <Widget>[
            CupertinoDialogAction(
              child: Text('Cancel'),
              isDestructiveAction: true,
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog only
                //_showProfileDetails(context, profile);
              },
            ),
            CupertinoDialogAction(
              child: Text('Confirm'),
              isDefaultAction: true,
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                Navigator.pop(context); // Close the bottom sheet
                tcpClient
                    ?.sendProfileSwitchCommand(profile); // Send the TCP command
              },
            ),
          ],
        );
      },
    );
  }

  void _createNewProfile() {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        final TextEditingController _newProfileController =
            TextEditingController();
        return CupertinoAlertDialog(
          title: Text('Create New Profile'),
          content: Column(
            children: [
              CupertinoTextField(
                controller: _newProfileController,
                placeholder: 'Enter profile name',
              ),
            ],
          ),
          actions: <Widget>[
            CupertinoDialogAction(
              child: Text('Cancel'),
              isDestructiveAction: true,
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            CupertinoDialogAction(
              child: Text('Create'),
              isDefaultAction: true,
              onPressed: () {
                if (_newProfileController.text.isNotEmpty) {
                  setState(() {
                    profiles.add(_newProfileController.text);
                    filteredProfiles.add(_newProfileController.text);
                  });
                  _firestoreService.addProfile(_newProfileController.text);
                  Navigator.of(context).pop(); // Close the dialog
                }
              },
            ),
          ],
        );
      },
    );
  }

  OverlayEntry _createOverlayEntry(BuildContext context, String profile) {
    return OverlayEntry(
      builder: (context) => GestureDetector(
        onTap: _removeOverlay,
        behavior: HitTestBehavior.opaque,
        child: Container(
          color: Color.fromARGB(180, 0, 0, 0),
          child: Center(
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setModalState) {
                return Material(
                  elevation: 8.0,
                  borderRadius: BorderRadius.circular(12),
                  child: CupertinoPopupSurface(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text('Profile Name: $profile',
                              style: TextStyle(fontSize: 18)),
                        ),
                        _buildDarkModeSwitch(setModalState),
                        _buildColorBlindSegmentedControl(setModalState),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildButton(
                                context: context,
                                text: 'Save',
                                onPressed: () {
                                  _removeOverlay();
                                  _showOverrideConfirmDialog(context);
                                },
                              ),
                              _buildButton(
                                context: context,
                                text: 'Recalibrate',
                                onPressed: () {
                                  _removeOverlay();
                                  _showRecalibrateConfirmDialog(context);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDarkModeSwitch(StateSetter setModalState) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Dark Mode', style: TextStyle(fontSize: 16)),
          CupertinoSwitch(
            value: _isDarkMode,
            onChanged: (bool value) {
              setModalState(() {
                _isDarkMode = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildColorBlindSegmentedControl(StateSetter setModalState) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Color Blind Mode', style: TextStyle(fontSize: 16)),
          CupertinoSegmentedControl<String>(
            children: const {
              'Normal': Padding(
                  padding: EdgeInsets.all(8.0), child: Text('Normal')),
              'Protanopia': Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Protanopia')),
              'Deuteranopia': Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Deuteranopia')),
              'Tritanopia': Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Tritanopia')),
            },
            groupValue: _colorBlindOption,
            onValueChanged: (String value) {
              setModalState(() {
                _colorBlindOption = value;
              });
            },
          ),
        ],
      ),
    );
  }

  void _showProfileDetails(BuildContext context, String profile) {
    _overlayEntry = _createOverlayEntry(context, profile);
    Overlay.of(context)!.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Widget _buildButton(
      {required BuildContext context,
      required String text,
      required VoidCallback onPressed}) {
    return CupertinoButton(
      color: CupertinoColors.activeBlue,
      child: Text(text),
      onPressed: onPressed,
    );
  }

  void _showOverrideConfirmDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text("Confirm Override"),
          content: const Text(
              "Are you sure you want to override the current profile?"),
          actions: <Widget>[
            CupertinoDialogAction(
              child: const Text('Cancel'),
              isDestructiveAction: true,
              onPressed: () {
                Navigator.of(context).pop();
                _showProfileDetails(context, 'Profile');
              },
            ),
            CupertinoDialogAction(
              child: const Text('Yes'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                // Send a command to override the profile
                tcpClient?.sendOverrideProfileCommand();
                // Optionally show a Cupertino-style snackbar equivalent
                showCupertinoDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return CupertinoAlertDialog(
                      title: Text('Profile overridden successfully.'),
                      actions: [
                        CupertinoDialogAction(
                          child: Text('OK'),
                          onPressed: () {
                            Navigator.of(context).pop();
                            _showProfileDetails(context, 'Profile');
                          },
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _showRecalibrateConfirmDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text("Confirm Recalibrate"),
          content: const Text("Are you sure you want to start recalibration?"),
          actions: <Widget>[
            CupertinoDialogAction(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
                _showProfileDetails(context, 'Profile');
              },
              isDestructiveAction: true,
            ),
            CupertinoDialogAction(
              child: const Text('Yes'),
              isDefaultAction: true,
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                // Send a command to override the profile
                tcpClient?.sendRecalibrateCommand();
                // Optionally show a Cupertino-style snackbar equivalent
                showCupertinoDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return CupertinoAlertDialog(
                      title: Text('Recalibrated successfully.'),
                      actions: [
                        CupertinoDialogAction(
                          child: Text('OK'),
                          onPressed: () {
                            Navigator.of(context).pop();
                            _showProfileDetails(context, 'Profile');
                          },
                        ),
                      ],
                    );
                  },
                );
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
        OutlinedButton.icon(
          onPressed: () => showCupertinoModalPopup<void>(
            context: context,
            builder: (BuildContext context) {
              return StatefulBuilder(
                builder: (BuildContext context, StateSetter setModalState) {
                  return Container(
                    height: MediaQuery.of(context).size.height * 0.5,
                    color:
                        CupertinoColors.systemBackground.resolveFrom(context),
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
                                child: Icon(isAscending
                                    ? CupertinoIcons.sort_up
                                    : CupertinoIcons.sort_down),
                                onPressed: () {
                                  _sortProfiles();
                                  setModalState(() {});
                                },
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                            child: _buildProfilesList(
                                context, setModalState, gameData)),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          icon: const Icon(Icons.switch_account_outlined),
          label: const Text(
            'Switch',
            style: TextStyle(fontSize: 14),
          ),
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
            foregroundColor:
                const Color.fromARGB(255, 42, 42, 42), // Text color
            backgroundColor:
                Colors.white, // Background color (optional for OutlinedButton)
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            side: BorderSide(color: Colors.black), // Border color and width
          ),
        ),
      ],
    );
  }

  Widget _buildProfilesList(
      BuildContext context, StateSetter setModalState, GameData gameData) {
    return Container(
      color: const Color.fromARGB(255, 225, 245, 254),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero, // Remove padding from ListView
              itemCount: filteredProfiles.length,
              itemBuilder: (context, index) {
                bool isCurrentProfile =
                    filteredProfiles[index] == gameData.currentProfile;
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: CupertinoButton(
                          color: isCurrentProfile
                              ? CupertinoColors.systemGrey
                              : CupertinoColors.activeBlue,
                          disabledColor: CupertinoColors.systemGrey4,
                          pressedOpacity: 0.8,
                          borderRadius: BorderRadius.circular(8.0),
                          onPressed: isCurrentProfile
                              ? null
                              : () => _confirmProfileChange(
                                  context, gameData, filteredProfiles[index]),
                          child: Text(
                            filteredProfiles[index],
                            style: TextStyle(
                              color: CupertinoColors.white,
                            ),
                          ),
                        ),
                      ),
                      CupertinoButton(
                        color: isCurrentProfile
                            ? CupertinoColors.systemGrey
                            : CupertinoColors.activeBlue,
                        disabledColor: CupertinoColors.systemGrey4,
                        pressedOpacity: 0.8,
                        borderRadius: BorderRadius.circular(8.0),
                        padding: EdgeInsets.symmetric(horizontal: 8.0),
                        onPressed: () => _showProfileDetails(
                            context, filteredProfiles[index]),
                        child: Icon(CupertinoIcons.settings,
                            color: CupertinoColors.white),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: CupertinoButton(
              borderRadius: BorderRadius.circular(8.0),
              onPressed: _createNewProfile,
              child: Text(
                'Create New Profile',
                style: TextStyle(color: Colors.black),
              ),
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
