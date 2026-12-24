import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/currency/cubit/currencies_cubit.dart';
import 'package:woolet/features/currency/domain/currency.dart';
import 'package:woolet/features/currency/widgets/currency_card.dart';
import 'package:woolet/shared/widgets/app_form_sheet.dart';
import 'package:woolet/shared/widgets/app_grouped_section.dart';

Future<Currency?> showCurrenciesSheet(
  BuildContext context, {
  String? selectedCode,
  Set<String>? allowedCodes,
}) => showAppFormSheet<Currency>(
  context: context,
  builder: (_) =>
      CurrenciesSheet(selectedCode: selectedCode, allowedCodes: allowedCodes),
);

class CurrenciesSheet extends StatelessWidget {
  const CurrenciesSheet({this.selectedCode, this.allowedCodes, super.key});

  final String? selectedCode;
  final Set<String>? allowedCodes;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CurrenciesCubit>();
    final state = cubit.state;
    final picking = selectedCode != null;
    return AppFormSheet(
      title: picking ? 'Валюта счёта' : 'Валюты',
      preferredHeight: picking ? null : 720,
      body: switch (state.status) {
        CurrenciesStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        CurrenciesStatus.failed => Center(
          child: TextButton(
            onPressed: cubit.load,
            child: const Text('Не удалось загрузить валюты. Повторить'),
          ),
        ),
        CurrenciesStatus.ready => AppGroupedSection(
          children: [
            for (final currency in state.currencies)
              if (allowedCodes?.contains(currency.code) ?? true)
                CurrencyCard(
                  currency: currency,
                  selected: currency.code == selectedCode,
                  onTap: picking
                      ? () => Navigator.of(context).pop(currency)
                      : null,
                ),
          ],
        ),
      },
    );
  }
}
