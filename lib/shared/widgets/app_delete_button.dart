import 'package:flutter/material.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/shared/constants/app_sizes.dart';
import 'package:woolet/shared/domain/record_in_use.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_circle_icon_button.dart';

/// Confirms deletion and closes the edit sheet only after a successful write.
class AppDeleteButton extends StatelessWidget {
  const AppDeleteButton({
    required this.tooltip,
    required this.message,
    required this.onDelete,
    super.key,
  });

  final String tooltip;
  final String message;
  final Future<void> Function()? onDelete;

  Future<void> _confirm(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DeleteDialog(
        title: '$tooltip?',
        message: message,
        onDelete: onDelete!,
      ),
    );
    if (deleted == true &&
        context.mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppCircleIconButton(
      iconAsset: AppIcons.trash,
      tooltip: tooltip,
      buttonSize: AppSizes.size36,
      iconSize: AppSizes.size18,
      backgroundColor: colors.error,
      iconColor: colors.onError,
      onPressed: onDelete == null ? null : () => _confirm(context),
    );
  }
}

class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog({
    required this.title,
    required this.message,
    required this.onDelete,
  });

  final String title;
  final String message;
  final Future<void> Function() onDelete;

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  bool _deleting = false;
  RecordInUse? _reason;
  bool get _linked => _reason != null;
  bool _failed = false;

  Future<void> _delete() async {
    if (_deleting) return;
    setState(() => _deleting = true);
    try {
      await widget.onDelete();
      if (mounted) Navigator.of(context).pop(true);
    } on RecordInUse catch (reason) {
      if (!mounted) return;
      setState(() {
        _reason = reason;
        _deleting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _deleting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_deleting,
      child: AlertDialog(
        scrollable: true,
        title: Text(
          _reason?.byBudget == true
              ? 'Категория в бюджете'
              : _linked
              ? 'Есть связанные операции'
              : widget.title,
        ),
        content: Text(
          _reason?.byBudget == true
              ? 'Сначала уберите категорию из связанных бюджетов.'
              : _linked
              ? 'Сначала измените или удалите связанные операции в истории.'
              : _failed
              ? 'Не удалось удалить. Попробуйте ещё раз.'
              : widget.message,
        ),
        actions: [
          TextButton(
            onPressed: _deleting
                ? null
                : () => Navigator.of(context).pop(false),
            child: Text(_linked ? 'Понятно' : 'Отмена'),
          ),
          if (!_linked)
            FilledButton(
              style: AppTheme.dangerButtonStyle(context),
              onPressed: _deleting ? null : _delete,
              child: const Text('Удалить'),
            ),
        ],
      ),
    );
  }
}
