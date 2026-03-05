import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../helpers/helpers.dart';

class NewsView extends StatefulWidget {
  const NewsView({super.key});

  @override
  State<NewsView> createState() => _NewsViewState();
}

class _NewsViewState extends State<NewsView> {
  bool loading = false;
  String? error;
  List posts = [];

  final String api = "https://wordpress.org/news/wp-json/wp/v2/posts?per_page=3&_embed";

  Future<void> getNews() async {
    setState(() {
      loading = true;
      error = null;
      posts = [];
    });

    try {
      final url = Uri.parse(api);
      final res = await http.get(url);

      if (res.statusCode != 200) {
        setState(() {
          loading = false;
          error = "No se pudo leer WordPress.";
        });
        return;
      }

      final data = jsonDecode(res.body) as List;
      setState(() {
        loading = false;
        posts = data;
      });
    } catch (_) {
      setState(() {
        loading = false;
        error = "Error consultando WordPress.";
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getNews();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Noticias WordPress")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Image.asset("assets/images/wordpress.png", height: 120, fit: BoxFit.contain),
          const SizedBox(height: 10),
          Text("API usada: $api"),
          const SizedBox(height: 12),
          if (loading) const Center(child: CircularProgressIndicator()),
          if (error != null) Text(error!),
          ...posts.map((p) {
            final title = stripHtml((p["title"]?["rendered"] ?? "").toString());
            final excerpt = stripHtml((p["excerpt"]?["rendered"] ?? "").toString());
            final link = (p["link"] ?? "").toString();

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(excerpt),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => openUrl(link),
                        icon: const Icon(Icons.open_in_new),
                        label: const Text("Visitar"),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: getNews, child: const Text("Actualizar")),
        ],
      ),
    );
  }
}