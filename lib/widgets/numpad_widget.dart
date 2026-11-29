import 'package:flutter/material.dart';

// The app's one keypad, for calculations and for currency amounts.
class NumpadWidget extends StatelessWidget {
  final List<List<String>> rows;
  final ValueChanged<String> onKeyPressed;
  // Shown dimmed and inactive (calculator operators while typing a currency amount).
  final Set<String> disabledKeys;

  const NumpadWidget({
    super.key,
    required this.rows,
    required this.onKeyPressed,
    this.disabledKeys = const {},
  });

  static final _operators = '÷ × - + % ^ √ sin cos tan log ln ( ) π'
      .split(' ')
      .toSet();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final row in rows)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final key in row) Expanded(child: _buildKey(context, key)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildKey(BuildContext context, String key) {
    final scheme = Theme.of(context).colorScheme;
    final isOperator = _operators.contains(key);
    // Keys are tinted by role; digits stay neutral.
    final (Color background, Color foreground) = switch (key) {
      '=' => (scheme.primary, scheme.onPrimary),
      'C' => (scheme.errorContainer, scheme.onErrorContainer),
      _ when isOperator || key == '⌫' => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      _ => (scheme.surfaceContainerHighest, scheme.onSurface),
    };
    final enabled = !disabledKeys.contains(key);

    return Padding(
      padding: const EdgeInsets.all(3),
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.25),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        ),
        onPressed: enabled ? () => onKeyPressed(key) : null,
        // Long labels ("sin") shrink to fit small keys.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            key,
            maxLines: 1,
            style: TextStyle(
              fontSize: isOperator ? 22 : 26,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
