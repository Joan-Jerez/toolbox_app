import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../helpers/helpers.dart';

class UniversitiesView extends StatefulWidget {
  const UniversitiesView({super.key});

  @override
  State<UniversitiesView> createState() => _UniversitiesViewState();
}

class _UniversitiesViewState extends State<UniversitiesView> {
  final controller = TextEditingController(text: "Dominican Republic");
  bool loading = false;
  String? error;
  List items = [];

  Future<void> search() async {
    final country = controller.text.trim();
    if (country.isEmpty) return;

    setState(() {
      loading = true;
      error = null;
      items = [];
    });

    try {
      final url = Uri.parse(
        "https://adamix.net/proxy.php?country=${Uri.encodeComponent(country)}",
      );
      final res = await http.get(url);
      final data = jsonDecode(res.body);

      final list = data is List ? data : (data["data"] as List? ?? []);
      setState(() {
        loading = false;
        items = list;
      });
    } catch (_) {
      setState(() {
        loading = false;
        error = "Error consultando universidades.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Universidades por País")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    labelText: "País en inglés",
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => search(),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: loading ? null : search,
                  child: loading
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(),
                  )
                      : const Text("Buscar"),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(error!),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final u = items[i] as Map<String, dynamic>;
                final name = (u["name"] ?? "").toString();
                final domains =
                    (u["domains"] as List?)?.map((e) => e.toString()).toList() ?? const [];
                final web =
                    (u["web_pages"] as List?)?.map((e) => e.toString()).toList() ?? const [];
                final domain = domains.isNotEmpty ? domains.first : "N/A";
                final link = web.isNotEmpty ? web.first : null;

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    title: Text(name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Dominio: $domain"),
                        if (link != null) Text("Web: $link"),
                      ],
                    ),
                    trailing: link == null
                        ? null
                        : IconButton(
                      icon: const Icon(Icons.open_in_new),
                      onPressed: () => openUrl(link),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}