import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF226B54),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F5F1),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  String _expression = '';
  double? _storedValue;
  String? _pendingOperator;
  bool _startNewNumber = false;

  void _inputDigit(String digit) {
    setState(() {
      if (_display == 'Error' || _startNewNumber) {
        _display = digit;
        _startNewNumber = false;
        return;
      }
      _display = _display == '0' ? digit : '$_display$digit';
    });
  }

  void _inputDecimal() {
    setState(() {
      if (_display == 'Error' || _startNewNumber) {
        _display = '0.';
        _startNewNumber = false;
      } else if (!_display.contains('.')) {
        _display = '$_display.';
      }
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _expression = '';
      _storedValue = null;
      _pendingOperator = null;
      _startNewNumber = false;
    });
  }

  void _toggleSign() {
    if (_display == '0' || _display == 'Error') return;
    setState(() {
      _display = _display.startsWith('-')
          ? _display.substring(1)
          : '-$_display';
    });
  }

  void _percent() {
    final value = double.tryParse(_display);
    if (value == null) return;
    setState(() {
      _display = _formatNumber(value / 100);
    });
  }

  void _chooseOperator(String operator) {
    final value = double.tryParse(_display);
    if (value == null) return;

    setState(() {
      if (_storedValue != null &&
          _pendingOperator != null &&
          !_startNewNumber) {
        final result = _calculate(_storedValue!, value, _pendingOperator!);
        if (result == null) {
          _showError();
          return;
        }
        _display = _formatNumber(result);
        _storedValue = result;
      } else {
        _storedValue = value;
      }
      _pendingOperator = operator;
      _expression = '$_display $operator';
      _startNewNumber = true;
    });
  }

  void _equals() {
    final left = _storedValue;
    final operator = _pendingOperator;
    final right = double.tryParse(_display);
    if (left == null || operator == null || right == null) return;

    final result = _calculate(left, right, operator);
    setState(() {
      if (result == null) {
        _showError();
        return;
      }
      _expression =
          '${_formatNumber(left)} $operator ${_formatNumber(right)} =';
      _display = _formatNumber(result);
      _storedValue = null;
      _pendingOperator = null;
      _startNewNumber = true;
    });
  }

  double? _calculate(double left, double right, String operator) {
    switch (operator) {
      case '+':
        return left + right;
      case '−':
        return left - right;
      case '×':
        return left * right;
      case '÷':
        return right == 0 ? null : left / right;
      default:
        return null;
    }
  }

  void _showError() {
    _display = 'Error';
    _expression = '';
    _storedValue = null;
    _pendingOperator = null;
    _startNewNumber = true;
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsPrecision(10).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  Widget _button(
    String label,
    VoidCallback onPressed, {
    Color? backgroundColor,
    Color? foregroundColor,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox.expand(
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: backgroundColor ?? Colors.white,
              foregroundColor: foregroundColor ?? const Color(0xFF20251F),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: EdgeInsets.zero,
            ),
            child: Text(
              label,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buttonRow(List<Widget> buttons) =>
      Expanded(child: Row(children: buttons));

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final operatorColor = const Color(0xFFDCE9E1);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Calculator',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
        backgroundColor: const Color(0xFFF4F5F1),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Column(
                children: [
                  Expanded(
                    flex: 3,
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 26),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            SizedBox(
                              height: 28,
                              child: Text(
                                _expression,
                                style: TextStyle(
                                  fontSize: 18,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                _display,
                                key: const ValueKey('calculator-display'),
                                style: const TextStyle(
                                  fontSize: 72,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: -2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Column(
                      children: [
                        _buttonRow([
                          _button('AC', _clear, backgroundColor: operatorColor),
                          _button(
                            '±',
                            _toggleSign,
                            backgroundColor: operatorColor,
                          ),
                          _button(
                            '%',
                            _percent,
                            backgroundColor: operatorColor,
                          ),
                          _button(
                            '÷',
                            () => _chooseOperator('÷'),
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                          ),
                        ]),
                        _buttonRow([
                          _button('7', () => _inputDigit('7')),
                          _button('8', () => _inputDigit('8')),
                          _button('9', () => _inputDigit('9')),
                          _button(
                            '×',
                            () => _chooseOperator('×'),
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                          ),
                        ]),
                        _buttonRow([
                          _button('4', () => _inputDigit('4')),
                          _button('5', () => _inputDigit('5')),
                          _button('6', () => _inputDigit('6')),
                          _button(
                            '−',
                            () => _chooseOperator('−'),
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                          ),
                        ]),
                        _buttonRow([
                          _button('1', () => _inputDigit('1')),
                          _button('2', () => _inputDigit('2')),
                          _button('3', () => _inputDigit('3')),
                          _button(
                            '+',
                            () => _chooseOperator('+'),
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                          ),
                        ]),
                        _buttonRow([
                          _button('0', () => _inputDigit('0'), flex: 2),
                          _button('.', _inputDecimal),
                          _button(
                            '=',
                            _equals,
                            backgroundColor: const Color(0xFF226B54),
                            foregroundColor: Colors.white,
                          ),
                        ]),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
