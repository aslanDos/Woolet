import 'package:flutter/material.dart';
import 'package:woolet/features/budget/widgets/budget_card.dart';
import 'package:woolet/features/budget/widgets/budget_content.dart';
import 'package:woolet/features/budget/widgets/budget_form_sheet.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_app_bar.dart';
import 'package:woolet/shared/widgets/app_circle_icon_button.dart';
import 'package:woolet/shared/widgets/app_empty_state.dart';
import 'package:woolet/shared/widgets/app_segmented_control.dart';

enum _Filter { all, active, finished }

class BudgetsPage extends StatefulWidget {
  const BudgetsPage({super.key});
  @override
  State<BudgetsPage> createState() => _BudgetsPageState();
}

class _BudgetsPageState extends State<BudgetsPage> {
  _Filter _filter = _Filter.all;

  Future<void> _create() async {
    final saved = await showBudgetFormSheet(context);
    if (mounted && saved == true) setState(() => _filter = _Filter.all);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppAppBar(
      title: 'Бюджеты',
      action: AppCircleIconButton.add(
        colors: Theme.of(context).colorScheme,
        tooltip: 'Добавить бюджет',
        onPressed: _create,
      ),
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacings.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacings.space8),
            AppSegmentedControl(
              value: _filter,
              options: const {
                _Filter.all: (label: 'Все', iconAsset: AppIcons.blocks),
                _Filter.active: (label: 'Активные', iconAsset: AppIcons.goal),
                _Filter.finished: (
                  label: 'Завершённые',
                  iconAsset: AppIcons.check,
                ),
              },
              onChanged: (value) => setState(() => _filter = value),
            ),
            Expanded(
              child: BudgetContent(
                builder: (context, data) {
                  if (data.budgets.isEmpty) {
                    return Center(
                      child: TextButton(
                        onPressed: _create,
                        child: const Text('Создать первый бюджет'),
                      ),
                    );
                  }
                  final visible = data.budgets
                      .where(
                        (item) => switch (_filter) {
                          _Filter.all => true,
                          _Filter.active => item.active(data.today),
                          _Filter.finished => item.finished(data.today),
                        },
                      )
                      .toList();
                  if (visible.isEmpty) {
                    return AppEmptyState(
                      showMascot: false,
                      message: _filter == _Filter.active
                          ? 'Нет активных бюджетов'
                          : 'Нет завершённых бюджетов',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.only(
                      top: AppSpacings.space16,
                      bottom: AppSpacings.space24,
                    ),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacings.space12),
                    itemBuilder: (_, index) =>
                        BudgetCard(budget: visible[index], data: data),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
