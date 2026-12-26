import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../services/ad_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/calculator_widget.dart';
import '../widgets/currency_converter_widget.dart';
import '../utils/currency_flags.dart';
import '../widgets/numpad_widget.dart';
import '../providers/calculator_provider.dart';
import '../providers/currency_provider.dart';
import 'history_screen.dart';

enum ActiveMode { calculator, currency }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isScientific = false;
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _menuOpen = false;
  ActiveMode _activeMode = ActiveMode.calculator;
  Function(String)? _currencyNumpadHandler;
  String? _currencyNamesLocale;
  late final AppLifecycleListener _lifecycle;

  static const _standardKeys = [
    ['C', '⌫', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['00', '0', '.', '='],
  ];
  static const _scientificKeys = [
    ['sin', 'cos', 'tan', 'log', 'ln'],
    ['(', ')', '^', '√', '÷'],
    ['7', '8', '9', 'C', '×'],
    ['4', '5', '6', '⌫', '-'],
    ['1', '2', '3', '%', '+'],
    ['00', '0', '.', 'π', '='],
  ];
  // In currency mode the same keypad types amounts; these keys have no meaning there.
  static const _calculatorOnlyKeys = {
    '÷', '×', '-', '+', '%', '^', '√', '(', ')', 'π', 'sin', 'cos', 'tan', 'log', 'ln',
  };

  @override
  void initState() {
    super.initState();
    // Rates can be days old when the app comes back from the background.
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<CurrencyProvider>().refreshIfStale(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Currency names follow the app language (loaded from Android once per language).
    final locale = Localizations.localeOf(context).toLanguageTag();
    if (locale != _currencyNamesLocale) {
      _currencyNamesLocale = locale;
      loadLocalCurrencyNames(locale).then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    // The active half is tinted; nothing moves or resizes when it changes.
    Color sectionColor(ActiveMode mode) =>
        _activeMode == mode ? scheme.surfaceContainerLow : scheme.surface;
    final calculatorSection = GestureDetector(
      onTap: () {
        setState(() {
          _activeMode = ActiveMode.calculator;
        });
      },
      child: Container(
        color: sectionColor(ActiveMode.calculator),
        // Numbers and keys keep calculator order in right-to-left languages.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: CalculatorWidget(isScientific: _isScientific),
        ),
      ),
    );
    final currencySection = GestureDetector(
      onTap: () {
        setState(() {
          _activeMode = ActiveMode.currency;
        });
      },
      child: Container(
        color: sectionColor(ActiveMode.currency),
        child: CurrencyConverterWidget(
          isActive: _activeMode == ActiveMode.currency,
          onCurrencyFieldTapped: () {
            setState(() {
              _activeMode = ActiveMode.currency;
            });
          },
          // Only stored for key presses; nothing on screen depends on it.
          onNumpadHandlerReady: (handler) => _currencyNumpadHandler = handler,
        ),
      ),
    );
    // Android 16 leaves the app on back even with the menu open, unless the route says it handles back.
    return PopScope(
      canPop: !_menuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _scaffoldKey.currentState?.closeDrawer();
      },
      child: Scaffold(
        key: _scaffoldKey,
        onDrawerChanged: (open) => setState(() => _menuOpen = open),
        appBar: AppBar(
          // Long translations shrink instead of being cut off.
          title: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.appTitle)),
          actions: [
            IconButton(
              icon: const Icon(Icons.functions),
              tooltip: l10n.scientificMode,
              isSelected: _isScientific,
              style: _isScientific ? IconButton.styleFrom(
                backgroundColor: scheme.primaryContainer,
                foregroundColor: scheme.onPrimaryContainer,
              ) : null,
              onPressed: () => setState(() {
                _isScientific = !_isScientific;
                if (_isScientific) _activeMode = ActiveMode.calculator;
              }),
            ),
            IconButton(
              icon: const Icon(Icons.history),
              tooltip: l10n.history,
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HistoryScreen()),
                );
                AdService().showAtTransition();
              },
            ),
          ],
        ),
        drawer: const AppDrawer(),
        // Keeps the bottom keypad row above the system navigation bar (edge-to-edge on Android 15+).
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // Calculator and currency share the space above the keypad in a fixed ratio.
              Expanded(flex: 2, child: calculatorSection),
              Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
              Expanded(flex: 3, child: currencySection),
              // One keypad with fixed keys and height for both halves.
              SizedBox(
                height: math.min(320.0, MediaQuery.sizeOf(context).height * 0.42),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: NumpadWidget(
                      rows: _isScientific ? _scientificKeys : _standardKeys,
                      disabledKeys: _activeMode == ActiveMode.currency ? _calculatorOnlyKeys : const {},
                      onKeyPressed: _activeMode == ActiveMode.calculator
                          ? _handleCalculatorKey
                          : _handleCurrencyKey,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleCalculatorKey(String key) {
    final calculatorProvider = Provider.of<CalculatorProvider>(
      context,
      listen: false,
    );
    if (key == 'C') {
      calculatorProvider.clear();
    } else if (key == '⌫') {
      calculatorProvider.delete();
    } else if (key == '=') {
      calculatorProvider.evaluate();
    } else {
      calculatorProvider.addToExpression(key);
    }
  }

  void _handleCurrencyKey(String key) {
    if (_currencyNumpadHandler != null) {
      _currencyNumpadHandler!(key);
    }
  }
}
