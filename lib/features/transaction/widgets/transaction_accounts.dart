import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/account_selector.dart';
import 'package:woolet/shared/widgets/app_circle_icon_button.dart';

/// Displays one account, or a pair with a button to reverse the transfer.
class TransactionAccounts extends StatelessWidget {
  const TransactionAccounts({
    required this.primaryAccount,
    required this.secondaryAccount,
    required this.isTransfer,
    required this.swapped,
    required this.onPrimaryPressed,
    required this.onSecondaryPressed,
    required this.onSwap,
    super.key,
  });

  final Account? primaryAccount;
  final Account? secondaryAccount;
  final bool isTransfer;
  final bool swapped;
  final VoidCallback onPrimaryPressed;
  final VoidCallback onSecondaryPressed;
  final VoidCallback? onSwap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : kThemeAnimationDuration;
    const curve = Curves.easeInOutCubic;

    Widget transferRow(
      Account? account, {
      required bool atTop,
      required VoidCallback onPressed,
    }) {
      return AnimatedAlign(
        alignment: atTop ? Alignment.topCenter : Alignment.bottomCenter,
        duration: duration,
        curve: curve,
        // Each alignment spans the height of both account rows.
        heightFactor: 2,
        child: Semantics(
          container: true,
          sortKey: OrdinalSortKey(atTop ? 0 : 2),
          label: atTop ? 'Счёт списания' : 'Счёт зачисления',
          child: AccountSelector(
            name:
                account?.name ?? (atTop ? 'Счёт списания' : 'Счёт зачисления'),
            balance: account?.formattedBalance,
            onPressed: onPressed,
            showSurface: false,
          ),
        ),
      );
    }

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadiuses.radius14),
      child: AnimatedCrossFade(
        crossFadeState: isTransfer
            ? CrossFadeState.showSecond
            : CrossFadeState.showFirst,
        duration: duration,
        sizeCurve: curve,
        alignment: Alignment.topCenter,
        firstChild: AccountSelector(
          name: primaryAccount?.name ?? 'Выбрать счёт',
          balance: primaryAccount?.formattedBalance,
          onPressed: onPrimaryPressed,
          showSurface: false,
        ),
        secondChild: Stack(
          children: [
            transferRow(
              primaryAccount,
              atTop: !swapped,
              onPressed: onPrimaryPressed,
            ),
            transferRow(
              secondaryAccount,
              atTop: swapped,
              onPressed: onSecondaryPressed,
            ),
            if (onSwap != null)
              Positioned.fill(
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: swapped ? 1 : 0),
                    duration: duration,
                    curve: curve,
                    builder: (context, position, child) {
                      // Fade the button while the account labels cross its center.
                      final distanceFromEnd = 0.5 - (position - 0.5).abs();
                      return Opacity(
                        opacity: (1 - distanceFromEnd / 0.12).clamp(0.0, 1.0),
                        child: child,
                      );
                    },
                    child: Semantics(
                      container: true,
                      sortKey: const OrdinalSortKey(1),
                      child: AppCircleIconButton(
                        iconAsset: AppIcons.arrowUpDown,
                        tooltip: 'Поменять счета местами',
                        buttonSize: AppSizes.size48,
                        iconSize: AppSizes.size16,
                        iconColor: colors.onSurfaceVariant,
                        onPressed: onSwap,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
