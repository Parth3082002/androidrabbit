import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'login_screen.dart';

/// After Lottie, opens [LoginScreen] (session is never restored from disk).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const String _lottieAsset = 'assets/lottie/Casino Wheel.json';

  late final AnimationController _controller;
  Timer? _fallback;
  bool _wentHome = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _fallback = Timer(const Duration(seconds: 6), _goHome);
  }

  void _goHome() {
    if (_wentHome || !mounted) return;
    _wentHome = true;
    _fallback?.cancel();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionDuration: const Duration(milliseconds: 450),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _fallback?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _controller.stop();
          _goHome();
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black,
                    Colors.grey.shade900,
                    const Color(0xFF1A0A05),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 100,
              height: 100,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Lottie.asset(
                    _lottieAsset,
                    controller: _controller,
                    fit: BoxFit.contain,
                    repeat: false,
                    onLoaded: (composition) {
                      _controller
                        ..duration = composition.duration
                        ..forward().whenComplete(_goHome);
                    },
                    errorBuilder: (_, Object error, __) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _goHome();
                      });
                      return const Icon(
                        Icons.casino,
                        size: 72,
                        color: Color(0xFFFFD700),
                      );
                    },
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 28,
              child: Text(
                'Tap to skip',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
