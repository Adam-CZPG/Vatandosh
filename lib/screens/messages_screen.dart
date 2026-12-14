import 'package:flutter/material.dart';

import '../theme.dart';

/// Xabarlar ekrani (keyingi bosqichda to'ldiriladi).
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Xabarlar')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Xabarlar bo\'limi keyingi bosqichda qo\'shiladi.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      ),
    );
  }
}
