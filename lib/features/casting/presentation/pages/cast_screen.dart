import 'package:flutter/material.dart';

class CastScreen extends StatelessWidget {
  const CastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cast Screen'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Cast Screen'),
      ),
    );
  }
}
