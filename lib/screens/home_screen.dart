import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/bet_model.dart';
import '../services/socket_service.dart';
import '../services/api_service.dart';
import '../widgets/number_wheel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int timer = 60;
  int points = 7000;
  int? publishedNumber;
  int selectedBetAmount = 50;

  Map<int, int> selectedBets = {};
  List<BetModel> betList = [];
  bool hasSentBetList = false;
  String userId = "123";

  final List<int> betAmounts = [50, 100, 200, 500, 1000];

  @override
  void initState() {
    super.initState();

    SocketService.connect();

    SocketService.socket.on(
  "timerUpdate",
  (data) async {
    final currentTimer =
        data as int;

    setState(() {
      timer = currentTimer;
    });

    if (currentTimer <= 20 &&
        !hasSentBetList &&
        betList.isNotEmpty) {
      hasSentBetList = true;

      log(
        "Sending bet list: ${betList.length}",
      );

      try {
        await ApiService.sendBetList(
          userId: userId,
          bets: betList,
        );

        log("Bet list sent");
      } catch (e) {
        log(
          "Send failed: $e",
        );
      }
    }
  },
);

    SocketService.socket.on("numberPublished", (data) {
      setState(() {
        publishedNumber = data["number"];
        selectedBets.clear();
        betList.clear();
        hasSentBetList = false;
      });
    });
  }

  Future<void> placeBet(int number) async {
    if (timer <= 30) return;

    betList.add(BetModel(selectedNumber: number, betAmount: selectedBetAmount));
    log(
  "Added bet: $number - $selectedBetAmount",
);

    setState(() {
      if (selectedBets.containsKey(number)) {
        selectedBets[number] = selectedBets[number]! + selectedBetAmount;
      } else {
        selectedBets[number] = selectedBetAmount;
      }

      points -= selectedBetAmount;
    });
  }

  int get totalBet {
    int total = 0;

    selectedBets.forEach((key, value) {
      total += value;
    });

    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset("assets/casino-bg.jpg", fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: const Color.fromARGB(71, 0, 0, 0)),
          ),

          SafeArea(
            child: Column(
              children: [
                topBar(),

                Expanded(child: Center(child: wheelSection())),

                betAmountSection(),

                const SizedBox(height: 20),

                numberSection(),

                const SizedBox(height: 15),

                totalBetSection(),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget topBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [scoreCard(), timerCard(), winnerCard()],
      ),
    );
  }

  Widget scoreCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black54,
        border: Border.all(color: Colors.amber),
      ),
      child: Column(
        children: [
          const Text("SCORE", style: TextStyle(color: Colors.white)),
          Text(
            "$points",
            style: const TextStyle(color: Colors.amber, fontSize: 22),
          ),
        ],
      ),
    );
  }

  Widget timerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.amber, width: 3),
      ),
      child: Text(
        "$timer",
        style: const TextStyle(color: Colors.white, fontSize: 28),
      ),
    );
  }

  Widget winnerCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black54,
        border: Border.all(color: Colors.amber),
      ),
      child: Column(
        children: [
          const Text("WINNER", style: TextStyle(color: Colors.white)),
          Text(
            publishedNumber?.toString() ?? "-",
            style: const TextStyle(color: Colors.amber, fontSize: 22),
          ),
        ],
      ),
    );
  }

  Widget wheelSection() {
    return Container(
      height: 220,
      width: 220,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.amber, width: 8),
      ),
      child: const Center(
        child: Text(
          "WHEEL",
          style: TextStyle(color: Colors.white, fontSize: 28),
        ),
      ),
    );
  }

  Widget betAmountSection() {
    return Column(
      children: [
        const Text("SELECT BET AMOUNT", style: TextStyle(color: Colors.white)),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children:
              betAmounts.map((amount) {
                final selected = selectedBetAmount == amount;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedBetAmount = amount;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: selected ? Colors.amber : Colors.black54,
                    ),
                    child: Text(
                      "$amount",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget numberSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(10, (index) {
        final selected = selectedBets.containsKey(index);

        return GestureDetector(
          onTap: () => placeBet(index),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 5),
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? Colors.red : Colors.white,
            ),
            child: Center(
              child: Text("$index", style: const TextStyle(fontSize: 20)),
            ),
          ),
        );
      }),
    );
  }

  Widget totalBetSection() {
    return Text(
      "TOTAL BET: $totalBet",
      style: const TextStyle(color: Colors.amber, fontSize: 22),
    );
  }
}
