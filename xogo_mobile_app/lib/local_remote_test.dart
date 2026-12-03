/// Local remote test: build with `--dart-define=LOCAL_REMOTE_TEST=true` to try
/// remote control and live video against the game running in the Unity editor
/// on the same Mac, without signing in. The app skips sign-in and shows the
/// headset [kLocalRemoteTestTicket] instead of a ticket from the API. Only the
/// Unity editor accepts that ticket; headset builds never do.
const bool kLocalRemoteTest = bool.fromEnvironment('LOCAL_REMOTE_TEST');

const String kLocalRemoteTestTicket = 'local-remote-test';
