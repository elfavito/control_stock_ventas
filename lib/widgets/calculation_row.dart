import 'package:flutter/material.dart';

class CalculationRow extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final double fontSize;

  const CalculationRow({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.fontSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: fontSize,
              color: color,
            ),
          ),
        ),
        Text(
          '\$${value.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
            color: color,
          ),
        ),
      ],
    );
  }
}