import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/account/subscribe_button.dart';
import 'package:xogo_mobile_app/api/api_client.dart';
import 'package:xogo_mobile_app/api/caretaker_api.dart';
import 'package:xogo_mobile_app/api/models.dart';
import 'package:xogo_mobile_app/home_screen/client_card.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';

/// Every linked Player, each with their tasks. The API doesn't push changes to
/// the app, so this reloads on a pull, on a notification, and on returning to it.
class CaretakerTasksList extends StatefulWidget {
  const CaretakerTasksList({super.key});

  @override
  State<CaretakerTasksList> createState() => CaretakerTasksListState();
}

/// Public so the screen around it can reload it on a pull.
class CaretakerTasksListState extends State<CaretakerTasksList>
    with WidgetsBindingObserver {
  late Future<List<LinkedPlayer>> _players;

  @override
  void initState() {
    super.initState();
    _players = CaretakerApi.instance.listPlayers();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _reload();
    }
  }

  Future<void> reload() => _reload();

  Future<void> _reload() async {
    final Future<List<LinkedPlayer>> players =
        CaretakerApi.instance.listPlayers();
    setState(() {
      _players = players;
    });
    CaretakerApi.instance.tasksChanged.value++;
    await players.catchError((_) => <LinkedPlayer>[]);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<LinkedPlayer>>(
      future: _players,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CupertinoActivityIndicator()),
          );
        }

        if (snapshot.hasError) {
          final Object? error = snapshot.error;
          return AaEmptyState(
            message: error is ApiException
                ? error.message
                : 'Check your internet connection, then try again.',
            actionLabel: 'Try again',
            onAction: _reload,
          );
        }

        final List<LinkedPlayer> players = snapshot.data ?? [];

        if (players.isEmpty) {
          return Column(
            children: [
              AaEmptyState(
                image: Image.asset('assets/images/nothing-todo.png', width: 180),
                message: 'Connect to a Player to see their tasks',
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: SubscribeButton(),
              ),
            ],
          );
        }

        return Column(
          children: [
            for (final LinkedPlayer player in players)
              ClientCard(key: ValueKey(player.playerId), player: player),
          ],
        );
      },
    );
  }
}
