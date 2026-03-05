import 'package:flutter/material.dart';
import 'views/home.dart';
import 'views/gender.dart';
import 'views/age.dart';
import 'views/universities.dart';
import 'views/weather.dart';
import 'views/pokemon.dart';
import 'views/news.dart';
import 'views/about.dart';

void main() {
  runApp(const ToolboxApp());
}

class ToolboxApp extends StatelessWidget {
  const ToolboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toolbox App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  final pages = const [
    HomeView(),
    GenderView(),
    AgeView(),
    UniversitiesView(),
    WeatherView(),
    PokemonView(),
    NewsView(),
    AboutView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: "Inicio"),
          NavigationDestination(icon: Icon(Icons.wc), label: "Género"),
          NavigationDestination(icon: Icon(Icons.cake), label: "Edad"),
          NavigationDestination(icon: Icon(Icons.school), label: "Uni"),
          NavigationDestination(icon: Icon(Icons.cloud), label: "Clima RD"),
          NavigationDestination(icon: Icon(Icons.catching_pokemon), label: "Poké"),
          NavigationDestination(icon: Icon(Icons.newspaper), label: "WP News"),
          NavigationDestination(icon: Icon(Icons.person), label: "Acerca"),
        ],
      ),
    );
  }
}