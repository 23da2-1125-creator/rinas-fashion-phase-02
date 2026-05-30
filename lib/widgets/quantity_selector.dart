import 'package:flutter/material.dart';

class QuantitySelector extends StatelessWidget {
  final int value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  const QuantitySelector(
      {super.key,
      required this.value,
      required this.onMinus,
      required this.onPlus});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 8)
          ]),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
              onPressed: onMinus,
              icon: const Icon(Icons.remove),
              visualDensity: VisualDensity.compact),
          Text('$value', style: const TextStyle(fontWeight: FontWeight.w800)),
          IconButton(
              onPressed: onPlus,
              icon: const Icon(Icons.add),
              visualDensity: VisualDensity.compact),
        ],
      ),
    );
  }
}
