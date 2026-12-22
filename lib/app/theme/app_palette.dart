import 'package:flutter/material.dart';

/// Account and category accents. Enum names are persisted as color keys.
enum AppPaletteColor {
  orange('Оранжевый', Color(0xFFD85A00)),
  peach('Персиковый', Color(0xFFD95B48)),
  sand('Песочный', Color(0xFFAF7900)),
  lime('Салатовый', Color(0xFF639024)),
  green('Зелёный', Color(0xFF19904A)),
  teal('Бирюзовый', Color(0xFF008C80)),
  blue('Голубой', Color(0xFF0786B9)),
  cobalt('Синий', Color(0xFF2266DE)),
  indigo('Индиго', Color(0xFF514DD8)),
  purple('Фиолетовый', Color(0xFF923FD1)),
  rose('Розовый', Color(0xFFD23182)),
  red('Красный', Color(0xFFD83438)),
  brown('Коричневый', Color(0xFF965D3D)),
  slate('Серо-синий', Color(0xFF576B84));

  const AppPaletteColor(this.label, this._accent);

  final String label;
  final Color _accent;

  ({Color ink, Color surface}) palette(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = colors.brightness == Brightness.dark;
    final ink = isDark ? Color.lerp(_accent, Colors.white, 0.36)! : _accent;
    return (ink: ink, surface: Color.lerp(colors.surface, ink, 0.16)!);
  }
}
