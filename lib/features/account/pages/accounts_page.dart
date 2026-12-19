import 'package:flutter/material.dart';

class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(
          'Accounts',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
