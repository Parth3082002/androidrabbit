import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Full-screen immersive UI (status + nav bar hidden). Call after route changes
/// on Android where system chrome may reset.
void applyImmersiveCasinoUi() {
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
}
