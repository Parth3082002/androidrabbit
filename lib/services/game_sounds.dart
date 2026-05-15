// import 'package:audioplayers/audioplayers.dart';

// /// Short UI sounds bundled under `assets/sounds/`.
// class GameSounds {
//   GameSounds._();
//   static final GameSounds instance = GameSounds._();

//   final AudioPlayer _bet = AudioPlayer();
//   final AudioPlayer _win = AudioPlayer();
//   final AudioPlayer _spin = AudioPlayer();

//   bool _ready = false;

//   Future<void> ensureInitialized() async {
//     if (_ready) return;
//     for (final p in [_bet, _win, _spin]) {
//       await p.setReleaseMode(ReleaseMode.stop);
//     }
//     _ready = true;
//   }

//   Future<void> playBet() async {
//     await ensureInitialized();
//     await _bet.stop();
//     await _bet.play(AssetSource('sounds/bet.wav'));
//   }

//   Future<void> playWin() async {
//     await ensureInitialized();
//     await _win.stop();
//     await _win.play(AssetSource('sounds/win.wav'));
//   }

//   Future<void> playSpin() async {
//     await ensureInitialized();
//     await _spin.stop();
//     await _spin.play(AssetSource('sounds/spin.wav'));
//   }

//   Future<void> dispose() async {
//     await _bet.dispose();
//     await _win.dispose();
//     await _spin.dispose();
//     _ready = false;
//   }
// }
