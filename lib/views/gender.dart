import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class GenderView extends StatefulWidget {
  const GenderView({super.key});

  @override
  State<GenderView> createState() => _GenderViewState();
}

class _GenderViewState extends State<GenderView> {
  final controller = TextEditingController();
  bool loading = false;

  String? gender;
  double? probability;

  Future<void> predict() async {
    final name = controller.text.trim();
    if (name.isEmpty) return;

    setState(() {
      loading = true;
      gender = null;
      probability = null;
    });

    final url = Uri.parse("https://api.genderize.io/?name=$name");
    final res = await http.get(url);
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    setState(() {
      loading = false;
      gender = data["gender"]?.toString();
      probability =
      (data["probability"] is num) ? (data["probability"] as num).toDouble() : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bg = (gender == "male")
        ? Colors.blue.shade100
        : (gender == "female")
        ? Colors.pink.shade100
        : Colors.white;

    return Scaffold(
      appBar: AppBar(title: const Text("Predecir Género")),
      backgroundColor: bg,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: "Nombre",
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => predict(),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: loading ? null : predict,
              child: loading
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator())
                  : const Text("Predecir"),
            ),
            const SizedBox(height: 16),
            if (gender != null) Text("Género: $gender"),
            if (probability != null)
              Text("Probabilidad: ${(probability! * 100).toStringAsFixed(1)}%"),
          ],
        ),
      ),
    );
  }
}