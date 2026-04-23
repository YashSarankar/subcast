import 'package:flutter/material.dart';

class MediaPickerScreen extends StatelessWidget {
  const MediaPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Media')),
      body: const Center(child: Text('Media Picker Screen')),
    );
  }
}
