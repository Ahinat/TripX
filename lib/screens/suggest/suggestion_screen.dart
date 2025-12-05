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

  List<Map<String, dynamic>> suggestions = [];

  void generateSuggestions() {
    final int? offDays = int.tryParse(offDayController.text);
    final int? budget = int.tryParse(budgetController.text);

    if (offDays == null || budget == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid numbers")),
      );
      return;
    }

    List<Map<String, dynamic>> ranked = [];

    for (var place in widget.allPlaces) {
      int score = 0;

      if (offDays >= place["min_days"] && offDays <= place["max_days"]) {
        score += 3;
      }

      if (budget >= place["estimated_cost"]) {
        score += 3;
      } else if (budget + 1000 >= place["estimated_cost"]) {
        score += 1;
      } else {
        score = 0;
      }

      if (score > 0) {
        place["score"] = score;
        ranked.add(place);
      }
    }

    ranked.sort((a, b) => b["score"].compareTo(a["score"]));

    setState(() {
      suggestions = ranked;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trip Suggestion")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Find your perfect destination!",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            // OFF DAYS INPUT
            TextField(
              controller: offDayController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "How many off days do you have?",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // BUDGET INPUT
            TextField(
              controller: budgetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "What is your max budget?",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: generateSuggestions,
                child: const Text("Find Suggestions"),
              ),
            ),

            const SizedBox(height: 20),

            suggestions.isEmpty
                ? const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Text(
                      "No suggestions yet.\nFill the fields above.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                )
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
                            padding: const EdgeInsets.all(16.0),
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

                                // DESCRIPTION
                                Text(place["description"]),

                                const SizedBox(height: 10),

                                // COST
                                Text(
                                  "Cost: ${place["estimated_cost"]} BDT",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                // DAYS
                                Text(
                                  "Recommended Days: ${place["min_days"]} days",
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
        ),
      ),
    );
  }
}
