import 'package:flutter/material.dart';

class Options extends StatelessWidget {
  final String option;
  final VoidCallback onTap;
  final Color color;
  final bool isSelected;

  const Options({
    Key? key,
    required this.option,
    required this.onTap,
    this.color = Colors.white,
    this.isSelected = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        width: 260,
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            width: 3,
            color: isSelected
                ? const Color(0xffA42FC1)
                : const Color(0xffA42FC1).withOpacity(0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              option,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
