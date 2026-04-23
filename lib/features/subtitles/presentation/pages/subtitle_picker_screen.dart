import 'package:flutter/material.dart';

class SubtitlePickerScreen extends StatelessWidget {
  const SubtitlePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subtitle Picker Screen'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Subtitle Picker Screen'),
      ),
    );
  }
}
