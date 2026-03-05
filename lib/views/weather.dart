import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WeatherView extends StatefulWidget {
  const WeatherView({super.key});

  @override
  State<WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<WeatherView> {
  bool loading = false;
  String? error;

  String? date;
  double? tMax;
  double? tMin;
  int? code;

  Future<void> getWeatherToday() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      const lat = 18.4861;
      const lon = -69.9312;

      final url = Uri.parse(
        "https://api.open-meteo.com/v1/forecast"
            "?latitude=$lat&longitude=$lon"
            "&daily=weathercode,temperature_2m_max,temperature_2m_min"
            "&timezone=America/Santo_Domingo",
      );

      final res = await http.get(url);
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final daily = data["daily"] as Map<String, dynamic>;

      final times = (daily["time"] as List).map((e) => e.toString()).toList();
      final maxs =
      (daily["temperature_2m_max"] as List).map((e) => (e as num).toDouble()).toList();
      final mins =
      (daily["temperature_2m_min"] as List).map((e) => (e as num).toDouble()).toList();
      final codes = (daily["weathercode"] as List).map((e) => (e as num).toInt()).toList();

      final now = DateTime.now();
      int idx = 0;
      for (int i = 0; i < times.length; i++) {
        final d = DateTime.parse(times[i]);
        if (d.year == now.year && d.month == now.month && d.day == now.day) {
          idx = i;
          break;
        }
      }

      setState(() {
        loading = false;
        date = times[idx];
        tMax = maxs[idx];
        tMin = mins[idx];
        code = codes[idx];
      });
    } catch (_) {
      setState(() {
        loading = false;
        error = "Error consultando el clima.";
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getWeatherToday();
  }

  String codeText(int? c) {
    if (c == null) return "N/A";
    if (c == 0) return "Despejado";
    if ([1, 2, 3].contains(c)) return "Parcialmente nublado";
    if ([45, 48].contains(c)) return "Niebla";
    if ([51, 53, 55].contains(c)) return "Llovizna";
    if ([61, 63, 65].contains(c)) return "Lluvia";
    if ([80, 81, 82].contains(c)) return "Chubascos";
    if ([95, 96, 99].contains(c)) return "Tormenta";
    return "Condición $c";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Clima en RD (Hoy)")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
            ? Center(child: Text(error!))
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Fecha: $date"),
            Text("Condición: ${codeText(code)}"),
            Text("Máx: ${tMax?.toStringAsFixed(1)} °C"),
            Text("Mín: ${tMin?.toStringAsFixed(1)} °C"),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: getWeatherToday,
              child: const Text("Actualizar"),
            ),
          ],
        ),
      ),
    );
  }
}