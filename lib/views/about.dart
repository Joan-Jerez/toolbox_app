import 'package:flutter/material.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Acerca de")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Image.asset("assets/images/me.jpg", height: 140, width: 140, fit: BoxFit.cover),
              ),
              const SizedBox(height: 16),
              const Text("Joan Jerez", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text("Flutter Developer"),
              const SizedBox(height: 10),
              const Text("Correo: johanjerez53@gmail.com"),
              const Text("Teléfono: +1 (829) 548-8730"),
              const Text("GitHub: github.com/joanjerez"),
            ],
          ),
        ),
      ),
    );
  }
}