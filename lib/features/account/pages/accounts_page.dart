import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/account/models/account.dart';
import 'package:woolet/features/account/state/accounts_cubit.dart';
import 'package:woolet/features/account/widgets/account_card.dart';
import 'package:woolet/features/account/widgets/account_form_sheet.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_action_button.dart';
import 'package:woolet/shared/widgets/app_balance_card.dart';
import 'package:woolet/shared/widgets/app_section_header.dart';

class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final accounts = context.watch<AccountsCubit>().state;
    final text = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacings.space16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Счета', style: text.headlineLarge),
                  ),
                ),
                const SizedBox(width: AppSpacings.space12),
                AppActionButton(
                  iconAsset: AppIcons.plus,
                  tooltip: 'Добавить счёт',
                  onPressed: () => showAccountFormSheet(context),
                  tonal: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacings.space24),
          AppBalanceCard(
            amount: totalAccountBalance(accounts),
            activeAccountsLabel: activeAccountsLabel(accounts.length),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacings.space24),
              children: [
                const SizedBox(height: AppSpacings.space24),

                AppSectionHeader(
                  title: 'Активные счета',
                  count: accounts.length,
                ),
                const SizedBox(height: AppSpacings.space12),
                for (final (index, account) in accounts.indexed)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacings.space16,
                      index == 0 ? 0 : AppSpacings.space12,
                      AppSpacings.space16,
                      0,
                    ),
                    child: AccountCard(account: account),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
