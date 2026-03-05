import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PokemonView extends StatefulWidget {
  const PokemonView({super.key});

  @override
  State<PokemonView> createState() => _PokemonViewState();
}

class _PokemonViewState extends State<PokemonView> {
  final controller = TextEditingController(text: "pikachu");
  final player = AudioPlayer();

  bool loading = false;
  String? error;

  String? name;
  String? imageUrl;
  int? baseExp;
  List<String> abilities = [];
  String? cryLatest;

  Future<void> fetchPokemon() async {
    final p = controller.text.trim().toLowerCase();
    if (p.isEmpty) return;

    setState(() {
      loading = true;
      error = null;
      name = null;
      imageUrl = null;
      baseExp = null;
      abilities = [];
      cryLatest = null;
    });

    try {
      final url = Uri.parse("https://pokeapi.co/api/v2/pokemon/$p");
      final res = await http.get(url);

      if (res.statusCode != 200) {
        setState(() {
          loading = false;
          error = "Pokémon no encontrado.";
        });
        return;
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final sprites = data["sprites"] as Map<String, dynamic>;
      final other = (sprites["other"] as Map<String, dynamic>?) ?? {};
      final official = (other["official-artwork"] as Map<String, dynamic>?) ?? {};
      final img = official["front_default"]?.toString() ?? sprites["front_default"]?.toString();

      final ab = (data["abilities"] as List)
          .map((e) => ((e as Map<String, dynamic>)["ability"] as Map<String, dynamic>)["name"].toString())
          .toList();

      final cries = (data["cries"] as Map<String, dynamic>?) ?? {};
      final latest = cries["latest"]?.toString();

      setState(() {
        loading = false;
        name = data["name"]?.toString();
        imageUrl = img;
        baseExp = (data["base_experience"] is num) ? (data["base_experience"] as num).toInt() : null;
        abilities = ab;
        cryLatest = latest;
      });
    } catch (_) {
      setState(() {
        loading = false;
        error = "Error consultando Pokémon.";
      });
    }
  }

  Future<void> playCry() async {
    final url = cryLatest;
    if (url == null || url.isEmpty) return;
    await player.stop();
    await player.play(UrlSource(url));
  }

  @override
  void dispose() {
    player.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pokémon")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: "Nombre (ej: pikachu)",
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => fetchPokemon(),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: loading ? null : fetchPokemon,
            child: loading
                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator())
                : const Text("Buscar"),
          ),
          const SizedBox(height: 12),
          if (error != null) Text(error!),
          if (name != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Nombre: $name", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    if (imageUrl != null) Image.network(imageUrl!, height: 220, fit: BoxFit.contain),
                    const SizedBox(height: 10),
                    Text("Experiencia base: ${baseExp ?? "N/A"}"),
                    const SizedBox(height: 10),
                    const Text("Habilidades:"),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: abilities.map((a) => Chip(label: Text(a))).toList(),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: cryLatest == null ? null : playCry,
                      icon: const Icon(Icons.volume_up),
                      label: const Text("Reproducir sonido (latest)"),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}