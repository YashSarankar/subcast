import 'package:flutter/material.dart';

class CastingScreen extends StatelessWidget {
  const CastingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cast')),
      body: const Center(child: Text('Casting Screen')),
    );
  }
}
