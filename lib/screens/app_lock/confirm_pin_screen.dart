import 'package:flutter/material.dart';

class ConfirmPinScreen extends StatefulWidget {
  final String firstPin;

  const ConfirmPinScreen({
    super.key,
    required this.firstPin,
  });

  @override
  State<ConfirmPinScreen> createState() =>
      _ConfirmPinScreenState();
}

class _ConfirmPinScreenState
    extends State<ConfirmPinScreen> {

  String pin = "";

  void addDigit(String digit) {
    if (pin.length >= 4) return;

    setState(() {
      pin += digit;
    });

    if (pin.length == 4) {
      Future.delayed(
        const Duration(milliseconds: 200),
        () {
          if (pin == widget.firstPin) {
            Navigator.pop(context, true);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("PINs do not match"),
              ),
            );

            setState(() {
              pin = "";
            });
          }
        },
      );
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
          color: Theme.of(context).colorScheme.primary,
          width: 2,
        ),
      ),
    );
  }

  Widget numberButton(String value) {
    return InkWell(
      borderRadius: BorderRadius.circular(40),
      onTap: () => addDigit(value),
      child: SizedBox(
        width: 75,
        height: 75,
        child: Center(
          child: Text(
            value,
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
              iconSize: 30,
            ),

            numberButton("0"),

            const SizedBox(
              width: 48,
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Confirm PIN"),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
          ),

          child: Column(
            children: [

              const SizedBox(height: 40),

              Icon(
                Icons.verified_user,
                size: 80,
                color: Theme.of(context)
                    .colorScheme
                    .primary,
              ),

              const SizedBox(height: 20),

              const Text(
                "Confirm your PIN",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "Re-enter your 4-digit PIN.",
                textAlign: TextAlign.center,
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
    );
  }
}