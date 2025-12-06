import 'package:flutter/material.dart';

class SuggestionScreen extends StatefulWidget {
  final List<Map<String, dynamic>> allPlaces;

  const SuggestionScreen({super.key, required this.allPlaces});

  @override
  State<SuggestionScreen> createState() => _SuggestionScreenState();
}

class _SuggestionScreenState extends State<SuggestionScreen> {
  final TextEditingController offDayController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();

  String? selectedDivision;

  List<Map<String, dynamic>> suggestions = [];
  int step = 0; // 0 = off days, 1 = budget, 2 = division, 3 = results

  // Division weights
  final Map<String, int> divisionWeight = {
    "Dhaka": 0,
    "Sylhet": 1,
    "Rangpur": 2,
    "Khulna": -1,
    "Chittagong": -2,
  };

  void nextStep() {
    if (step == 0 && offDayController.text.isEmpty) {
      showError("Enter off days");
      return;
    }

    if (step == 1 && budgetController.text.isEmpty) {
      showError("Enter your budget");
      return;
    }

    if (step == 2 && selectedDivision == null) {
      showError("Select a division");
      return;
    }

    if (step == 2) {
      generateSuggestions();
    }

    setState(() => step++);
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------------- ML MODEL WITH DIVISION DISTANCE ----------------
  void generateSuggestions() {
    final int? offDays = int.tryParse(offDayController.text);
    final int? budget = int.tryParse(budgetController.text);

    if (offDays == null || budget == null || selectedDivision == null) return;

    int userW = divisionWeight[selectedDivision]!;

    List<Map<String, dynamic>> ranked = [];

    for (var place in widget.allPlaces) {
      int score = 0;
      int placeW = divisionWeight[place["division"]] ?? 0;
      int distance = (placeW - userW).abs();

      // ML adaptation
      int baseCost = place["estimated_cost"];
      double baseMin = place["min_days"].toDouble();
      double baseMax = place["max_days"].toDouble();

      int adjustedCost = baseCost + (distance * 800);
      double adjustedMinDays = baseMin + (distance * 0.5);
      double adjustedMaxDays = baseMax + (distance * 0.5);

      // Scoring logic
      if (offDays >= adjustedMinDays && offDays <= adjustedMaxDays) score += 3;
      if (budget >= adjustedCost) score += 3;

      if (score > 0) {
        ranked.add({
          ...place,
          "adjusted_cost": adjustedCost,
          "adjusted_min": adjustedMinDays.toStringAsFixed(1),
          "adjusted_max": adjustedMaxDays.toStringAsFixed(1),
          "score": score,
        });
      }
    }

    ranked.sort((a, b) => b["score"].compareTo(a["score"]));

    suggestions = ranked;
  }

  // ------------------ DYNAMIC QUESTION UI ------------------
  Widget getQuestionUI() {
    if (step == 0) {
      return fadeSlide(
        Column(
          key: const ValueKey(0),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "How many off days do you have?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: offDayController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Enter days",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            nextButton("Next"),
          ],
        ),
      );
    }

    if (step == 1) {
      return fadeSlide(
        Column(
          key: const ValueKey(1),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "What is your maximum budget?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: budgetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Enter budget",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            nextButton("Next"),
          ],
        ),
      );
    }

    if (step == 2) {
      return fadeSlide(
        Column(
          key: const ValueKey(2),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Which division are you from?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: selectedDivision,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Select Division",
              ),
              items:
                  divisionWeight.keys
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
              onChanged: (val) {
                setState(() => selectedDivision = val);
              },
            ),
            const SizedBox(height: 20),
            nextButton("Show Suggestions"),
          ],
        ),
      );
    }

    return const SizedBox();
  }

  Widget nextButton(String text) => SizedBox(
    width: double.infinity,
    child: ElevatedButton(onPressed: nextStep, child: Text(text)),
  );

  Widget fadeSlide(Widget child) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder:
          (c, anim) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(anim),
            child: FadeTransition(opacity: anim, child: c),
          ),
      child: child,
    );
  }

  // ------------------ RESULTS UI ------------------
  Widget getSuggestionUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElevatedButton(
          onPressed: () => setState(() => step = 0),
          child: const Text("Re-adjust Filters"),
        ),
        const SizedBox(height: 20),

        suggestions.isEmpty
            ? const Text("No results found. Try changing your inputs.")
            : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: suggestions.length,
              itemBuilder: (context, index) {
                final place = suggestions[index];

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        place["image"],
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),

                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place["name"],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),

                            Text(place["description"]),
                            const SizedBox(height: 10),

                            Text(
                              "Cost: ${place["adjusted_cost"]} BDT",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              "Recommended Days: ${place["adjusted_min"]} Days",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              "Location: ${place["district"]}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      ],
    );
  }

  // ------------------ MAIN UI ------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trip Suggestion")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: step < 3 ? getQuestionUI() : getSuggestionUI(),
      ),
    );
  }
}
