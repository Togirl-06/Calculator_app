import 'package:flutter/material.dart';

/// Features implemented:
///   1. Theme Toggle   – sun/moon icon switches between light and dark palettes
///   2. Clear / AC     – resets display, stored number, and operator to initial state
///   4. Button Press Animations – AnimatedContainer scale effect


void main() => runApp(const CalculatorApp());
class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  /// Feature 1 – Theme Toggle
  bool _isDarkMode = false;

  void _toggleTheme() => setState(() => _isDarkMode = !_isDarkMode);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      // Feature 1 – apply the selected ThemeData
      theme: _isDarkMode ? _darkTheme : _lightTheme,
      home: CalculatorHome(
        isDarkMode: _isDarkMode,
        onThemeToggle: _toggleTheme,
      ),
    );
  }
}

/// Light theme color scheme
final ThemeData _lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: const Color(0xFFF2F2F2),
  colorScheme: const ColorScheme.light(
    primary: Colors.pink,
    secondary: Colors.cyan,
    surface: Colors.white,
  ),
);

/// Dark theme color scheme
final ThemeData _darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xFF1C1C1E),
  colorScheme: const ColorScheme.dark(
    primary: Colors.purpleAccent,
    secondary: Colors.cyan,
    surface: Color(0xFF2C2C2E),
  ),
);

class CalculatorHome extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  const CalculatorHome({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  State<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends State<CalculatorHome> {
  // ── Calculator State ────────────────────────────────────────────────────────
  String _displayValue = '0';   
  double _firstOperand = 0;     
  String _operator = '';       
  bool _waitingForSecond = false; 

  // ── Feature 2 – AC/Clear 
  /// Resets the calculator entirely to its initial state.
  void _clearAll() {
    setState(() {
      _displayValue = '0';
      _firstOperand = 0;
      _operator = '';
      _waitingForSecond = false;
    });
  }

  /// Appends a digit (or decimal point) to the current display.
  void _onDigit(String digit) {
    setState(() {
      if (_waitingForSecond) {
        // Start entering the second operand
        _displayValue = digit == '.' ? '0.' : digit;
        _waitingForSecond = false;
      } else {
        if (digit == '.' && _displayValue.contains('.')) return; // no double dots
        _displayValue =
            (_displayValue == '0' && digit != '.') ? digit : _displayValue + digit;
      }
    });
  }

  /// Stores the current number as the first operand and records the operator.
  void _onOperator(String op) {
    setState(() {
      _firstOperand = double.tryParse(_displayValue) ?? 0;
      _operator = op;
      _waitingForSecond = true;
    });
  }

  // ── Equals 
  void _onEquals() {
    if (_operator.isEmpty) return; // nothing to calculate

    final double secondOperand = double.tryParse(_displayValue) ?? 0;

    // pick the right arithmetic operation
    double result;
    switch (_operator) {
      case '+':
        result = _firstOperand + secondOperand;
        break;
      case '-':
        result = _firstOperand - secondOperand;
        break;
      case '*':
        result = _firstOperand * secondOperand;
        break;
      case '/':
        // Edge case: division by zero
        if (secondOperand == 0) {
          setState(() {
            _displayValue = 'Error';
            _operator = '';
            _waitingForSecond = false;
          });
          return;
        }
        result = _firstOperand / secondOperand;
        break;
      default:
        return;
    }

    setState(() {
      // Show integer when result has no fractional part (e.g. 6.0 → "6")
      _displayValue = result == result.truncateToDouble()
          ? result.toInt().toString()
          : result.toString();
      _operator = '';
      _waitingForSecond = false;
    });
  }

  /// Returns colours based on the button category for visual grouping.
  Color _buttonColor(String label) {
    final cs = Theme.of(context).colorScheme;
    if (label == 'AC') return Colors.redAccent;
    if (['+', '-', '*', '/'].contains(label)) return cs.primary;
    if (label == '=') return cs.secondary;
    return cs.surface;
  }

  Color _buttonTextColor(String label) {
    if (['+', '-', '*', '/', '=', 'AC'].contains(label)) return Colors.white;
    return Theme.of(context).colorScheme.onSurface;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Calculator', style: TextStyle(fontWeight: FontWeight.bold)),
        // Feature 1 – Theme Toggle button with sun/moon icon
        actions: [
          IconButton(
            tooltip: widget.isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                widget.isDarkMode ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                key: ValueKey(widget.isDarkMode),
                color: cs.primary,
              ),
            ),
            onPressed: widget.onThemeToggle,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ── Display Area
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.bottomRight,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (_operator.isNotEmpty)
                        Text(
                          '$_firstOperand $_operator',
                          style: TextStyle(
                            fontSize: 16,
                            color: cs.onSurface.withOpacity(0.4),
                          ),
                        ),
                      // Main display value
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _displayValue,
                          style: TextStyle(
                            fontSize: 64,
                            fontWeight: FontWeight.w300,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ── Button Grid
              Expanded(
                flex: 4,
                child: _buildButtonGrid(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the 4×5 button grid layout.
  Widget _buildButtonGrid() {
    final List<List<String>> layout = [
      ['AC', '±',  '%',  '/'],
      ['7',  '8',  '9',  '*'],
      ['4',  '5',  '6',  '-'],
      ['1',  '2',  '3',  '+'],
      ['  0   ',   '.',  '='],
    ];

    return Column(
      children: layout.map((row) {
        return Expanded(
          child: Row(
            children: row.map((label) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: _CalcButton(
                    label: label,
                    color: _buttonColor(label),
                    textColor: _buttonTextColor(label),
                    onTap: () => _handleButtonTap(label),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  void _handleButtonTap(String label) {
    switch (label) {
      // Feature 2 – Clear / AC
      case 'AC':
        _clearAll();
        break;

      case '=':
        _onEquals();
        break;

      case '+':
      case '-':
      case '*':
      case '/':
        _onOperator(label);
        break;

      // Sign toggle
      case '±':
        setState(() {
          final val = double.tryParse(_displayValue) ?? 0;
          _displayValue = (-val) == (-val).truncateToDouble()
              ? (-val).toInt().toString()
              : (-val).toString();
        });
        break;

      // Percentage
      case '%':
        setState(() {
          final val = double.tryParse(_displayValue) ?? 0;
          final pct = val / 100;
          _displayValue = pct == pct.truncateToDouble()
              ? pct.toInt().toString()
              : pct.toString();
        });
        break;

      // Digit / decimal
      default:
        _onDigit(label);
    }
  }
}

// Feature 4: Button Press Animations via InkWell + AnimatedContainer
class _CalcButton extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _CalcButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<_CalcButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
        transform: Matrix4.identity()
          ..scale(_isPressed ? 0.93 : 1.0),
        decoration: BoxDecoration(
          color: _isPressed
              ? widget.color.withOpacity(0.75)
              : widget.color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _isPressed
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: Text(
          widget.label,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: widget.textColor,
          ),
        ),
      ),
    );
  }
}