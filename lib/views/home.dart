import 'package:flutter/material.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Toolbox App")),
      body: Center(
        child: Image.asset(
          "assets/images/toolbox.png",
          height: 260,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}