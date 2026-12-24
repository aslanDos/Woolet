import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/account/cubit/accounts_cubit.dart';
import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/features/account/widgets/account_card.dart';
import 'package:woolet/features/account/widgets/account_form_sheet.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_grouped_section.dart';
import 'package:woolet/shared/widgets/app_action_button.dart';
import 'package:woolet/shared/widgets/app_balance_card.dart';
import 'package:woolet/shared/widgets/app_empty_state.dart';
import 'package:woolet/shared/widgets/app_section_header.dart';
import 'package:woolet/shared/widgets/app_tab_header.dart';

class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<AccountsCubit>();
    final state = cubit.state;
    final accounts = state.accounts;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          AppTabHeader(
            title: 'Счета',
            action: AppActionButton(
              iconAsset: AppIcons.plus,
              tooltip: 'Добавить счёт',
              onPressed: () => showAccountFormSheet(context),
              tonal: true,
            ),
          ),
          const SizedBox(height: AppSpacings.space24),
          AppBalanceCard(
            amount: totalAccountBalance(accounts),
            activeAccountsLabel: activeAccountsLabel(accounts.length),
          ),

          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.only(top: AppSpacings.space24),
                  sliver: SliverToBoxAdapter(
                    child: AppSectionHeader(
                      title: 'Активные счета',
                      count: accounts.length,
                    ),
                  ),
                ),
                if (state.status == AccountsStatus.loading)
                  const SliverToBoxAdapter(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state.status == AccountsStatus.failed)
                  SliverToBoxAdapter(
                    child: Center(
                      child: TextButton(
                        onPressed: cubit.retry,
                        child: const Text('Повторить загрузку счетов'),
                      ),
                    ),
                  )
                else if (accounts.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyState(message: 'У вас пока нет счетов.'),
                  ),
                if (accounts.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacings.space16,
                      AppSpacings.space12,
                      AppSpacings.space16,
                      AppSpacings.space24,
                    ),
                    sliver: SliverList.builder(
                      itemCount: accounts.length,
                      itemBuilder: (_, index) {
                        final account = accounts[index];
                        return AppGroupedItem(
                          index: index,
                          count: accounts.length,
                          child: AccountCard(
                            account: account,
                            onTap: () =>
                                showAccountFormSheet(context, account: account),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
