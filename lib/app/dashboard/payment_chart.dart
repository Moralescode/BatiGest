import 'package:flutter/material.dart';

class PaymentChart extends StatelessWidget {
  final List<Map<String, dynamic>> paymentData;

  const PaymentChart({super.key, required this.paymentData});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statistiques des paiements',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: CustomPaint(
                painter: _PaymentChartPainter(paymentData: paymentData),
                size: const Size(double.infinity, 200),
              ),
            ),
            const SizedBox(height: 16),
            _buildLegend(),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem('Payé', Colors.green),
        _buildLegendItem('En attente', Colors.orange),
        _buildLegendItem('En retard', Colors.red),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _PaymentChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> paymentData;

  _PaymentChartPainter({required this.paymentData});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Calculer les valeurs maximales pour l'échelle
    double maxValue = 0;
    for (var data in paymentData) {
      final total = (data['paid'] as int) + (data['pending'] as int) + (data['overdue'] as int);
      if (total > maxValue) {
        maxValue = total.toDouble();
      }
    }

    if (maxValue == 0) {
      maxValue = 1; // Éviter la division par zéro
    }

    final double barWidth = size.width / paymentData.length;
    final double spacing = barWidth * 0.2;
    final double actualBarWidth = barWidth - spacing;

    // Dessiner les barres pour chaque mois
    for (int i = 0; i < paymentData.length; i++) {
      final data = paymentData[i];
      final double x = i * barWidth + spacing / 2;
      
      final int paid = data['paid'] as int;
      final int pending = data['pending'] as int;
      final int overdue = data['overdue'] as int;
      
      final double totalHeight = size.height - 40; // Laisser de la place pour les étiquettes
      
      // Calculer les hauteurs proportionnelles
      final double paidHeight = (paid / maxValue) * totalHeight;
      final double pendingHeight = (pending / maxValue) * totalHeight;
      final double overdueHeight = (overdue / maxValue) * totalHeight;
      
      double currentY = size.height - 20; // Commencer depuis le bas
      
      // Dessiner les barres empilées (de bas en haut: payé, en attente, en retard)
      
      // Barre payée (verte)
      if (paid > 0) {
        paint.color = Colors.green;
        canvas.drawRect(
          Rect.fromLTWH(
            x,
            currentY - paidHeight,
            actualBarWidth,
            paidHeight,
          ),
          paint,
        );
        currentY -= paidHeight;
      }
      
      // Barre en attente (orange)
      if (pending > 0) {
        paint.color = Colors.orange;
        canvas.drawRect(
          Rect.fromLTWH(
            x,
            currentY - pendingHeight,
            actualBarWidth,
            pendingHeight,
          ),
          paint,
        );
        currentY -= pendingHeight;
      }
      
      // Barre en retard (rouge)
      if (overdue > 0) {
        paint.color = Colors.red;
        canvas.drawRect(
          Rect.fromLTWH(
            x,
            currentY - overdueHeight,
            actualBarWidth,
            overdueHeight,
          ),
          paint,
        );
      }
      
      // Dessiner le label du mois
      final textPainter = TextPainter(
        text: TextSpan(
          text: data['month'] as String,
          style: const TextStyle(color: Colors.black, fontSize: 12),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x + actualBarWidth / 2 - textPainter.width / 2, size.height - 20),
      );
    }
    
    // Dessiner les lignes de grille
    paint.color = Colors.grey.withValues(alpha: 0.3);
    paint.style = PaintingStyle.stroke;
    for (int i = 1; i <= 4; i++) {
      final double y = size.height - 20 - (i * (size.height - 40) / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}