import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/api/api_client.dart';
import 'package:xogo_mobile_app/api/avatar_view.dart';
import 'package:xogo_mobile_app/api/caretaker_api.dart';
import 'package:xogo_mobile_app/api/models.dart';
import 'package:xogo_mobile_app/env/colors.dart';
import 'package:xogo_mobile_app/home_screen/client_info_bottom_sheet.dart';
import 'subscribe_text_field.dart'; // Import the new widget

class SubscribedClientsList extends StatefulWidget {
  const SubscribedClientsList({super.key});

  @override
  _SubscribedClientsListState createState() => _SubscribedClientsListState();
}

class _SubscribedClientsListState extends State<SubscribedClientsList> {
  bool _isLoadingClients = true;
  String _errorMessageClients = '';
  List<LinkedPlayer> _clients = [];

  @override
  void initState() {
    super.initState();
    _fetchSubscribedClients();
  }

  Future<void> _fetchSubscribedClients() async {
    setState(() {
      _isLoadingClients = true;
      _errorMessageClients = '';
    });

    try {
      final List<LinkedPlayer> players =
          await CaretakerApi.instance.listPlayers();
      if (!mounted) {
        return;
      }
      setState(() {
        _clients = players;
        _isLoadingClients = false;
      });
    } on ApiException catch (e) {
      _showLoadError(e.message);
    } catch (_) {
      _showLoadError('Check your internet connection, then try again.');
    }
  }

  void _showLoadError(String message) {
    if (mounted) {
      setState(() {
        _errorMessageClients = message;
        _isLoadingClients = false;
      });
    }
  }

  Future<void> _unsubscribe(LinkedPlayer client) async {
    try {
      await CaretakerApi.instance.unlinkPlayer(client.playerId);
      // Refresh the list after removing the connection
      await _fetchSubscribedClients();
    } on ApiException catch (e) {
      _showSnackBar(e.message);
    } catch (_) {
      _showSnackBar('Check your internet connection, then try again.');
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  void _confirmUnsubscribe(LinkedPlayer client) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Remove connection'),
          content: Text('Are you sure you want to remove ${client.label}?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            ElevatedButton(
              child: const Text('Yes', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                Navigator.of(context).pop(); // Close the dialog
                await _unsubscribe(client);
              },
            ),
          ],
        );
      },
    );
  }

  void _unfocusTextField() {
    FocusScope.of(context).unfocus();
  }

  Future<void> _showClientInfo(LinkedPlayer client) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) => ClientInfoBottomSheet(player: client),
    );
    // The sheet can change the Player's avatar
    await _fetchSubscribedClients();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _unfocusTextField,
      behavior: HitTestBehavior.deferToChild, // Updated behavior
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: xogoBlue,
          title: const Text(
            'Connections',
            style: TextStyle(
                fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          centerTitle: true,
        ),
        backgroundColor: Colors.white, // Set Scaffold background color to white
        body: Column(
          children: [
            // Use the new SubscribeTextField widget
            const SubscribeTextField(),
            const SizedBox(height: 16),
            const Text(
              "Added Connections",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: _isLoadingClients
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessageClients.isNotEmpty
                      ? Center(child: Text(_errorMessageClients))
                      : _clients.isEmpty
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/nothing-todo.png',
                                  width: 200,
                                ),
                                const Center(
                                    child: Text('No connected Players yet.')),
                              ],
                            )
                          : ListView.builder(
                              itemCount: _clients.length,
                              itemBuilder: (context, index) {
                                final LinkedPlayer client = _clients[index];
                                final String? email = client.email;
                                return ListTile(
                                  leading: GestureDetector(
                                    onTap: () => _showClientInfo(client),
                                    child: AvatarView(
                                      avatar: client.avatar,
                                      radius: 28,
                                    ),
                                  ),
                                  title: Text(client.label),
                                  subtitle: email != null && email != client.label
                                      ? Text(email)
                                      : null,
                                  trailing: TextButton(
                                    style: TextButton.styleFrom(
                                      backgroundColor:
                                          Colors.grey[300], // Gray background
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    onPressed: () =>
                                        _confirmUnsubscribe(client),
                                    child: const Text(
                                      'Remove',
                                      style: TextStyle(
                                        color: Colors.black, // Black text
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
