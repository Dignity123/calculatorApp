import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatefulWidget {
  const CalculatorApp({Key? key}) : super(key: key);

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  bool isDarkMode = true;

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: CalculatorScreen(
        toggleTheme: toggleTheme,
        isDarkMode: isDarkMode,
      ),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkMode;

  const CalculatorScreen({
    Key? key,
    required this.toggleTheme,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String display = "0"; // Full expression or result
  String currentInput = "0"; // Current number being typed
  String firstOperand = "";
  String operator = "";
  bool shouldResetDisplay = false;

  void onNumberPressed(String number) {
    setState(() {
      if (shouldResetDisplay) {
        currentInput = number;
        shouldResetDisplay = false;
      } else if (currentInput == "0") {
        currentInput = number;
      } else {
        currentInput += number;
      }

      display = firstOperand.isNotEmpty && operator.isNotEmpty
          ? "$firstOperand $operator $currentInput"
          : currentInput;
    });
  }

  void onOperatorPressed(String op) {
    setState(() {
      firstOperand = currentInput;
      operator = op;
      shouldResetDisplay = true;
      display = "$firstOperand $operator";
    });
  }

  void calculateResult() {
    double num1 = double.tryParse(firstOperand) ?? 0;
    double num2 = double.tryParse(currentInput) ?? 0;
    double result = 0;

    if (operator == "/" && num2 == 0) {
      setState(() {
        display = "Error";
        resetCalculator();
      });
      return;
    }

    switch (operator) {
      case "+":
        result = num1 + num2;
        break;
      case "-":
        result = num1 - num2;
        break;
      case "*":
        result = num1 * num2;
        break;
      case "/":
        result = num1 / num2;
        break;
    }

    String formattedResult = result % 1 == 0
        ? result.toInt().toString()
        : result.toString();

    setState(() {
      display = formattedResult;
      currentInput = formattedResult;
      firstOperand = "";
      operator = "";
      shouldResetDisplay = true;
    });
  }

  void resetCalculator() {
    firstOperand = "";
    operator = "";
    currentInput = "0";
    shouldResetDisplay = true;
  }

  void clearAll() {
    setState(() {
      display = "0";
      currentInput = "0";
      firstOperand = "";
      operator = "";
      shouldResetDisplay = false;
    });
  }

  Widget buildButton(String text, {Color? color}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(20),
            backgroundColor: color,
          ),
          onPressed: () {
            if ("0123456789".contains(text)) {
              onNumberPressed(text);
            } else if (["+", "-", "*", "/"].contains(text)) {
              onOperatorPressed(text);
            } else if (text == "=") {
              calculateResult();
            } else if (text == "C") {
              clearAll();
            }
          },
          child: Text(
            text,
            style: const TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Calculator"),
        actions: [
          IconButton(
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: widget.toggleTheme,
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.all(24),
            child: Text(
              display,
              style: const TextStyle(fontSize: 48),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Row(children: [
                  buildButton("7"),
                  buildButton("8"),
                  buildButton("9"),
                  buildButton("/", color: Colors.orange),
                ]),
                Row(children: [
                  buildButton("4"),
                  buildButton("5"),
                  buildButton("6"),
                  buildButton("*", color: Colors.orange),
                ]),
                Row(children: [
                  buildButton("1"),
                  buildButton("2"),
                  buildButton("3"),
                  buildButton("-", color: Colors.orange),
                ]),
                Row(children: [
                  buildButton("C", color: Colors.red),
                  buildButton("0"),
                  buildButton("=", color: Colors.green),
                  buildButton("+", color: Colors.orange),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
