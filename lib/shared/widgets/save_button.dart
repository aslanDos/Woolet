import 'package:flutter/material.dart';

class SaveButton extends StatelessWidget {
  const SaveButton({required this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) =>
      FilledButton(onPressed: onPressed, child: const Text('Сохранить'));
}
