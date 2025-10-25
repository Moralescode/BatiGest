import 'package:flutter/material.dart';

class MobileOperatorLogo extends StatelessWidget {
  final String operatorId;
  final double size;

  const MobileOperatorLogo({
    super.key,
    required this.operatorId,
    this.size = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;

    switch (operatorId) {
      case 'orange':
        color = const Color(0xFFFF6600);
        icon = Icons.phone_android;
        break;
      case 'mtn':
        color = const Color(0xFFFF0000);
        icon = Icons.phone_android;
        break;
      case 'wave':
        color = const Color(0xFF0066FF);
        icon = Icons.waves;
        break;
      case 'moov':
        color = const Color(0xFF009900);
        icon = Icons.phone_android;
        break;
      default:
        color = Colors.grey;
        icon = Icons.phone_android;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: size * 0.6,
      ),
    );
  }
}