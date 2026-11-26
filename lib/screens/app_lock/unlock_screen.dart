import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_lock_provider.dart';

class UnlockScreen extends StatefulWidget {
  const UnlockScreen({super.key});

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen> {
  String pin = "";
  bool wrongPin = false;

  void addDigit(String digit) {
    if (pin.length >= 4) return;

    setState(() {
      pin += digit;
      wrongPin = false;
    });

    if (pin.length == 4) {
      Future.delayed(const Duration(milliseconds: 150), verifyPin);
    }
  }

  void verifyPin() {
    final provider =
        context.read<AppLockProvider>();

    if (provider.verifyPin(pin)) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        pin = "";
        wrongPin = true;
      });
    }
  }

  void deleteDigit() {
    if (pin.isEmpty) return;

    setState(() {
      pin = pin.substring(0, pin.length - 1);
    });
  }

  Widget circle(int index) {
    final filled = index < pin.length;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled
            ? Theme.of(context).colorScheme.primary
            : Colors.transparent,
        border: Border.all(
          width: 2,
          color: wrongPin
              ? Colors.red
              : Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget numberButton(String number) {
    return InkWell(
      borderRadius: BorderRadius.circular(40),
      onTap: () => addDigit(number),
      child: SizedBox(
        width: 75,
        height: 75,
        child: Center(
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget keypad() {
    return Column(
      children: [

        for (var row in const [
          ['1','2','3'],
          ['4','5','6'],
          ['7','8','9'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceEvenly,
              children: row
                  .map((e) => numberButton(e))
                  .toList(),
            ),
          ),

        Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceEvenly,
          children: [

            IconButton(
              onPressed: deleteDigit,
              icon: const Icon(
                Icons.backspace_outlined,
              ),
            ),

            numberButton("0"),

            const SizedBox(width: 48),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    return PopScope(
      canPop: false,
      child: Scaffold(

        appBar: AppBar(
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: const Text("Unlock SpendWise"),
        ),

        body: SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 24,
            ),

            child: Column(
              children: [

                const SizedBox(height: 40),

                Icon(
                  Icons.lock,
                  size: 80,
                  color: Theme.of(context)
                      .colorScheme
                      .primary,
                ),

                const SizedBox(height: 20),

                const Text(
                  "Enter your PIN",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  wrongPin
                      ? "Incorrect PIN"
                      : "Unlock SpendWise",
                  style: TextStyle(
                    color: wrongPin
                        ? Colors.red
                        : Colors.grey,
                  ),
                ),

                const SizedBox(height: 40),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: List.generate(
                    4,
                    (index) => Padding(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 10,
                      ),
                      child: circle(index),
                    ),
                  ),
                ),

                const Spacer(),

                keypad(),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}