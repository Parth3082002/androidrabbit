import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/bet_model.dart';
import 'package:particles_flutter/particles_flutter.dart';

import '../services/api_service.dart';
import '../services/auth_session.dart';
import '../services/socket_service.dart';
import '../services/system_ui.dart';
import '../widgets/number_wheel.dart';

import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  /// Same order as classic target boards: 1 … 9, then 0.
  static const List<int> _numberPickOrder = [1, 2, 3, 4, 5, 6, 7, 8, 9, 0];

  int timer = 60;
  int points = 512344;
  int? publishedNumber;
  int selectedBetAmount = 50;
  bool isSpinning = false;

  Map<int, int> selectedBets = {};
  List<BetModel> betList = [];
  bool hasSentBetList = false;

  final List<int> leftAmounts = [50, 100, 200, 300, 500];
  final List<int> rightAmounts = [1000, 2000, 3000, 4000, 5000];

  @override
  void initState() {
    super.initState();

    if (!AuthSession.isSignedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        );
      });
      return;
    }

    WidgetsBinding.instance.addObserver(this);

    applyImmersiveCasinoUi();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) applyImmersiveCasinoUi();
    });

    SocketService.connect();
    _fetchWallet();

    SocketService.socket.on("timerUpdate", (data) async {
      final currentTimer = data as int;

      setState(() {
        timer = currentTimer;
      });

      if (currentTimer == 55) {
        log("Fetching wallet for next round...");
        _fetchWallet();
      }

      if (currentTimer <= 20 && !hasSentBetList && betList.isNotEmpty) {
        hasSentBetList = true;

        log("Sending bet list: ${betList.length}");

        try {
          await ApiService.sendBetList(
            userId: AuthSession.userId ?? '',
            bets: betList,
          );

          log("Bet list sent");
        } catch (e) {
          log("Send failed: $e");
        }
      }
    });

    SocketService.socket.on("numberPublished", (data) {
      final raw = data["number"];
      final n =
          raw is int
              ? raw
              : raw is num
              ? raw.toInt()
              : int.tryParse("$raw");

      setState(() {
        publishedNumber = n;
        selectedBets.clear();
        betList.clear();
        hasSentBetList = false;
        isSpinning = true;
      });
    });
  }

  Future<void> _fetchWallet() async {
    try {
      final balance = await ApiService.getMyWalletBalance();

      if (!mounted) return;

      setState(() {
        points = balance;
      });
    } catch (e) {
      log("Wallet fetch failed: $e");
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      applyImmersiveCasinoUi();
    }
  }

  Future<void> placeBet(int number) async {
    if (timer <= 30) return;
    if (selectedBetAmount <= 0) return;

    betList.add(BetModel(selectedNumber: number, betAmount: selectedBetAmount));
    log("Added bet: $number - $selectedBetAmount");

    setState(() {
      if (selectedBets.containsKey(number)) {
        selectedBets[number] = selectedBets[number]! + selectedBetAmount;
      } else {
        selectedBets[number] = selectedBetAmount;
      }

      points -= selectedBetAmount;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: CircularParticle(
              isRandomColor: false,
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              particleColor: Colors.amber.withValues(alpha: 0.4),
              numberOfParticles: 80,
              speedOfParticles: 1.2,
              maxParticleSize: 6,
            ),
          ),
          Positioned.fill(
            child: Image.asset("assets/casino-bg.jpg", fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: const Color.fromARGB(97, 0, 0, 0)),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CircularParticle(
                isRandomColor: false,
                width: double.infinity,
                height: double.infinity,
                particleColor: const Color.fromARGB(160, 255, 215, 120),
                numberOfParticles: 95,
                speedOfParticles: 1.35,
                maxParticleSize: 18,
                onTapAnimation: false,
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CircularParticle(
                isRandomColor: false,
                width: double.infinity,
                height: double.infinity,
                particleColor: const Color.fromARGB(120, 255, 255, 255),
                numberOfParticles: 55,
                speedOfParticles: 0.85,
                maxParticleSize: 10,
                onTapAnimation: false,
              ),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: Column(
                children: [
                  topBar(),
                  Expanded(child: Center(child: wheelSection())),
                  const SizedBox(height: 70),
                  betAmountSection(),
                  const SizedBox(height: 30),
                  numberSection(),
                  totalBetSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget topBar() {
    final timeStr =
        "${(timer ~/ 60).toString().padLeft(2, '0')}:${(timer % 60).toString().padLeft(2, '0')}";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              infoCard(title: "SCORE", value: "$points"),
              const SizedBox(height: 8),
              infoCard(title: "TIMER", value: timeStr),
            ],
          ),
          const Spacer(),
          if (AuthSession.role != null && AuthSession.role!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 20, right: 8),
              child: Text(
                AuthSession.role!,
                style: TextStyle(
                  color: Colors.amber.shade200,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          infoCard(title: "WINNER", value: publishedNumber?.toString() ?? "-"),
        ],
      ),
    );
  }

  Widget infoCard({required String title, required String value}) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.8, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOut,
          builder: (_, double scale, Widget? child) {
            return Transform.scale(scale: scale, child: child);
          },
          child: Container(
            width: 90,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withValues(alpha: 0.7),
                  blurRadius: 18,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Text(
              value,
              style: const TextStyle(color: Colors.black, fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget wheelSection() {
    return SizedBox(
      height: 100,
      child: NumberWheel(
        isSpinning: isSpinning,
        result: publishedNumber,
        onSpinComplete: (_) {
          if (!mounted) return;
          setState(() => isSpinning = false);
        },
      ),
    );
  }

  Widget betAmountSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [amountColumn(leftAmounts), amountColumn(rightAmounts)],
      ),
    );
  }

  Widget amountColumn(List<int> amounts) {
    return Row(
      children:
          amounts.map((amount) {
            final selected = selectedBetAmount == amount;

            return GestureDetector(
              onTap: () async {
                setState(() {
                  selectedBetAmount = amount;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                width: 50,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? Colors.amber : Colors.red.shade700,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber, width: 2),
                ),
                child: Text(
                  "$amount",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget numberSection() {
    return SizedBox(
      height: 80,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final n in _numberPickOrder)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: bettingNumberCard(n),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget bettingNumberCard(int number) {
    final bet = selectedBets[number] ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = (constraints.maxWidth * 0.55).clamp(26.0, 48.0);

        return GestureDetector(
          onTap: () => placeBet(number),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _betAmountSlot(bet),
              const SizedBox(height: 2),
              Expanded(
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: side,
                    height: side,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.orange.shade700,
                          Colors.deepOrange.shade600,
                        ],
                      ),
                      border: Border.all(
                        color: const Color(0xFFD4AF37),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withValues(alpha: 0.45),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      "$number",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: side * 0.42,
                        fontWeight: FontWeight.bold,
                        shadows: const [
                          Shadow(
                            color: Colors.black54,
                            offset: Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Gold-framed strip above the number (Fun Target style).
  Widget _betAmountSlot(int bet) {
    return SizedBox(
      height: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bet > 0 ? const Color(0xFFFFF8E7) : const Color(0xFFF5ECD7),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFC9A227), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: Text(
            bet > 0 ? "$bet" : "",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: bet > 0 ? Colors.black87 : Colors.black26,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget totalBetSection() {
    final text = timer <= 30 ? "BETS CLOSED" : "PLACE YOUR BETS";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(6),
      color: Colors.black87,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: timer <= 30 ? Colors.red : Colors.amber,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }
}
