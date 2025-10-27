import 'package:flutter/material.dart';

class SeatWidget extends StatelessWidget {
  final String seatId;
  final bool reserved;
  final bool selected;
  final VoidCallback? onTap;

  const SeatWidget({
    super.key,
    required this.seatId,
    this.reserved = false,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    if (reserved) color = Colors.red;
    else if (selected) color = Colors.deepPurple;
    else color = Colors.green[300]!;

    return GestureDetector(
      onTap: reserved ? null : onTap,
      child: Container(
        width: 44,
        height: 44,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
            child: Text(
              seatId,
              style: const TextStyle(fontSize: 12, color: Colors.white),
            )),
      ),
    );
  }
}
