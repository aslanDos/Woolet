import 'package:flutter/material.dart';

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(
          'Services',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
