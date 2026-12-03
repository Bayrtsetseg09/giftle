import 'package:flutter/material.dart';

class GiftlyWordmark extends StatelessWidget {
  const GiftlyWordmark({super.key, this.fontSize = 24});

  final double fontSize;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: fontSize + 12,
        height: fontSize + 12,
        decoration: BoxDecoration(
          color: const Color(0xFFFCE9E6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.redeem_rounded,
          color: const Color(0xFF941D27),
          size: fontSize + 1,
        ),
      ),
      const SizedBox(width: 8),
      RichText(
        text: TextSpan(
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.1,
          ),
          children: const [
            TextSpan(text: 'Gift', style: TextStyle(color: Color(0xFF3C171B))),
            TextSpan(text: 'ly', style: TextStyle(color: Color(0xFF941D27))),
            TextSpan(text: '.', style: TextStyle(color: Color(0xFFF1C65B))),
          ],
        ),
      ),
    ],
  );
}

class GiftlyAppBarTitle extends StatelessWidget {
  const GiftlyAppBarTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const GiftlyWordmark(fontSize: 17),
      const SizedBox(width: 10),
      Container(width: 1, height: 21, color: const Color(0xFFE6D7D2)),
      const SizedBox(width: 10),
      Flexible(child: Text(title, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
    ],
  );
}
