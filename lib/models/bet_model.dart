class BetModel {
  final int selectedNumber;
  final int betAmount;

  BetModel({
    required this.selectedNumber,
    required this.betAmount,
  });

  Map<String, dynamic> toJson() {
    return {
      "selectedNumber": selectedNumber,
      "betAmount": betAmount,
    };
  }
}