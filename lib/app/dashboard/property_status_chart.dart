import 'package:flutter/material.dart';
import 'dart:math';

class PropertyStatusChart extends StatelessWidget {
  final int availableCount;
  final int occupiedCount;

  const PropertyStatusChart({
    super.key,
    required this.availableCount,
    required this.occupiedCount,
  });

  @override
  Widget build(BuildContext context) {
    final int totalCount = availableCount + occupiedCount;
    
    if (totalCount == 0) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Text(
                'Statut des propriétés',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text('Aucune donnée disponible'),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statut des propriétés',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                SizedBox(
                  height: 150,
                  width: 150,
                  child: CustomPaint(
                    painter: _PropertyStatusChartPainter(
                      availableCount: availableCount,
                      occupiedCount: occupiedCount,
                    ),
                  ),
                ),
                _buildLegend(availableCount, occupiedCount, totalCount),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(int available, int occupied, int total) {
    final double availablePercentage = (available / total) * 100;
    final double occupiedPercentage = (occupied / total) * 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLegendItem(
          'Disponible', 
          Colors.green, 
          available, 
          availablePercentage
        ),
        const SizedBox(height: 8),
        _buildLegendItem(
          'Occupée', 
          Colors.red, 
          occupied, 
          occupiedPercentage
        ),
        const SizedBox(height: 16),
        const Divider(),
        const SizedBox(height: 8),
        Text(
          'Total: $total',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(
    String label, 
    Color color, 
    int count, 
    double percentage
  ) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          color: color,
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('$count ($percentage.toStringAsFixed(1)%)'),
          ],
        ),
      ],
    );
  }
}

class _PropertyStatusChartPainter extends CustomPainter {
  final int availableCount;
  final int occupiedCount;

  _PropertyStatusChartPainter({
    required this.availableCount,
    required this.occupiedCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final int totalCount = availableCount + occupiedCount;
    if (totalCount == 0) return;

    final double centerX = size.width / 2;
    final double centerY = size.height / 2;
    final double radius = min(size.width, size.height) / 2 - 10;

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;

    // Calculer les angles
    final double availableAngle = (availableCount / totalCount) * 2 * pi;
    final double occupiedAngle = (occupiedCount / totalCount) * 2 * pi;

    // Dessiner la partie disponible (verte)
    if (availableCount > 0) {
      paint.color = Colors.green;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
        -pi / 2, // Commencer depuis le haut
        availableAngle,
        false,
        paint,
      );
    }

    // Dessiner la partie occupée (rouge)
    if (occupiedCount > 0) {
      paint.color = Colors.red;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
        -pi / 2 + availableAngle, // Commencer après la partie verte
        occupiedAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}