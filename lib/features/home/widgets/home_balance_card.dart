import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/app/theme/app_colors.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';

/// Displays the total balance, a visibility toggle, and a link to active accounts.
class HomeBalanceCard extends StatefulWidget {
  const HomeBalanceCard({
    required this.amount,
    required this.activeAccountsLabel,
    this.onAccountsPressed,
    super.key,
  });

  final String amount;
  final String activeAccountsLabel;
  final VoidCallback? onAccountsPressed;

  @override
  State<HomeBalanceCard> createState() => _HomeBalanceCardState();
}

class _HomeBalanceCardState extends State<HomeBalanceCard> {
  bool _isBalanceVisible = true;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const foreground = AppColors.surface;
    const linearGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFAA38), Color(0xFFFF8A18), Color(0xFFFF7A00)],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.space16),
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppRadiuses.radius24),
                ),
                child: const DecoratedBox(
                  decoration: BoxDecoration(gradient: linearGradient),
                  child: CustomPaint(painter: _BalanceWavePainter()),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacings.space16,
                      vertical: AppSpacings.space12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Общий баланс',
                                style: textTheme.bodyMedium!.copyWith(
                                  color: foreground,
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: _isBalanceVisible
                                  ? 'Скрыть баланс'
                                  : 'Показать баланс',
                              onPressed: () => setState(
                                () => _isBalanceVisible = !_isBalanceVisible,
                              ),
                              icon: SvgPicture.asset(
                                _isBalanceVisible
                                    ? AppIcons.eye
                                    : AppIcons.eyeOff,
                                width: AppSizes.size16,
                                height: AppSizes.size16,
                                colorFilter: const ColorFilter.mode(
                                  foreground,
                                  BlendMode.srcIn,
                                ),
                                excludeFromSemantics: true,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          _isBalanceVisible ? widget.amount : '••••••',
                          semanticsLabel: _isBalanceVisible
                              ? null
                              : 'Баланс скрыт',
                          style: textTheme.amountLarge.copyWith(
                            color: foreground,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: AppSpacings.space8),
                        Semantics(
                          button: true,
                          enabled: widget.onAccountsPressed != null,
                          child: InkWell(
                            onTap: widget.onAccountsPressed,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    widget.activeAccountsLabel,
                                    style: textTheme.bodyMedium!.copyWith(
                                      color: foreground,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacings.space4),
                                SvgPicture.asset(
                                  AppIcons.chevronRight,
                                  width: AppSizes.size16,
                                  height: AppSizes.size16,
                                  colorFilter: const ColorFilter.mode(
                                    foreground,
                                    BlendMode.srcIn,
                                  ),
                                  excludeFromSemantics: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: AppSpacings.space16,
                  ),
                  child: Transform.translate(
                    offset: const Offset(0, AppSpacings.space6),
                    child: Image.asset(
                      'assets/mascots/woolet_balance_fox.png',
                      width: (constraints.maxWidth * 0.28)
                          .clamp(0.0, AppSizes.size134)
                          .toDouble(),
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints the lighter orange wave across the bottom of the card.
class _BalanceWavePainter extends CustomPainter {
  const _BalanceWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    final wave = Path()
      ..moveTo(width * 0.26, height)
      ..cubicTo(
        width * 0.40,
        height * 0.48,
        width * 0.45,
        height * 0.96,
        width * 0.56,
        height * 0.68,
      )
      ..cubicTo(
        width * 0.70,
        height * 0.28,
        width * 0.74,
        height * 0.84,
        width * 0.87,
        height * 0.61,
      )
      ..quadraticBezierTo(width * 0.95, height * 0.50, width, height * 0.61)
      ..lineTo(width, height)
      ..close();
    canvas.drawPath(
      wave,
      Paint()..color = AppColors.primaryLight.withValues(alpha: 0.38),
    );
  }

  @override
  bool shouldRepaint(covariant _BalanceWavePainter oldDelegate) => false;
}
