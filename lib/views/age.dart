import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AgeView extends StatefulWidget {
  const AgeView({super.key});

  @override
  State<AgeView> createState() => _AgeViewState();
}

class _AgeViewState extends State<AgeView> {
  final controller = TextEditingController();
  bool loading = false;

  int? age;
  String stage = "";
  String imageAsset = "assets/images/young.png";

  Future<void> predict() async {
    final name = controller.text.trim();
    if (name.isEmpty) return;

    setState(() {
      loading = true;
      age = null;
      stage = "";
    });

    final url = Uri.parse("https://api.agify.io/?name=$name");
    final res = await http.get(url);
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    final a = (data["age"] is num) ? (data["age"] as num).toInt() : null;

    String s;
    String img;

    if (a == null) {
      s = "Sin dato";
      img = "assets/images/young.png";
    } else if (a < 18) {
      s = "Joven";
      img = "assets/images/young.png";
    } else if (a < 60) {
      s = "Adulto";
      img = "assets/images/adult.png";
    } else {
      s = "Anciano";
      img = "assets/images/elder.png";
    }

    setState(() {
      loading = false;
      age = a;
      stage = s;
      imageAsset = img;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Determinar Edad")),
      body: ListView(
        padding: const EdgeInsets.all(16),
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
                : const Text("Calcular"),
          ),
          const SizedBox(height: 16),
          if (stage.isNotEmpty) Text("Estado: $stage"),
          if (age != null) Text("Edad: $age"),
          const SizedBox(height: 12),
          if (stage.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                imageAsset,
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
        ],
      ),
    );
  }
}