import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/account/cubit/accounts_cubit.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/widgets/account_card.dart';
import 'package:woolet/features/account/widgets/account_form_sheet.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/widgets/app_circle_icon_button.dart';
import 'package:woolet/shared/widgets/app_empty_state.dart';
import 'package:woolet/shared/widgets/app_form_sheet.dart';

Future<Account?> showAccountsSheet(
  BuildContext context, {
  int? selectedId,
  int? excludedId,
}) {
  final cubit = context.read<AccountsCubit>();
  return showAppFormSheet<Account>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: AccountsSheet(selectedId: selectedId, excludedId: excludedId),
    ),
  );
}

class AccountsSheet extends StatelessWidget {
  const AccountsSheet({this.selectedId, this.excludedId, super.key});

  final int? selectedId;
  final int? excludedId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<AccountsCubit>();
    final state = cubit.state;
    final accounts = state.accounts.where(
      (account) => account.id != excludedId,
    );

    return AppFormSheet(
      title: 'Счета',
      preferredHeight: 580,
      headerAction: state.status == AccountsStatus.ready
          ? AppCircleIconButton.add(
              colors: Theme.of(context).colorScheme,
              tooltip: 'Добавить счёт',
              onPressed: () => showAccountFormSheet(context),
            )
          : null,
      body: switch (state.status) {
        AccountsStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        AccountsStatus.failed => Column(
          children: [
            const Text('Не удалось загрузить счета.'),
            TextButton(onPressed: cubit.retry, child: const Text('Повторить')),
          ],
        ),
        AccountsStatus.ready =>
          accounts.isEmpty
              ? AppEmptyState(
                  message: excludedId == null
                      ? 'У вас пока нет счетов. Добавьте счёт для операции.'
                      : 'Добавьте ещё один счёт для перевода.',
                )
              : Column(
                  spacing: AppSpacings.space12,
                  children: [
                    for (final account in accounts)
                      Semantics(
                        key: ValueKey(account.id),
                        selected: account.id == selectedId,
                        child: AccountCard(
                          account: account,
                          onTap: () => Navigator.of(context).pop(account),
                          onLongPress: () =>
                              showAccountFormSheet(context, account: account),
                        ),
                      ),
                  ],
                ),
      },
    );
  }
}
