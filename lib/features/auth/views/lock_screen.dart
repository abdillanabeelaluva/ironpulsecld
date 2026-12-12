import 'package:flutter/material.dart';

class LockScreen extends StatelessWidget {
  const LockScreen({super.key});

  // Lock screen placeholder UI build cheyyan.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lock Screen')),
      body: const SizedBox.shrink(),
    );
  }
}
