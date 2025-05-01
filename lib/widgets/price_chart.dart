import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';

class PriceChart extends StatelessWidget {
  const PriceChart({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Datos de ejemplo para el gráfico
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: _generateRandomData(),
              isCurved: true,
              color: Colors.blue.withAlpha(51),
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.blue.withOpacity(0.2),
              ),
            ),
          ],
          lineTouchData: const LineTouchData(enabled: false),
        ),
      ),
    );
  }

  // Genera datos aleatorios para simular un gráfico
  List<FlSpot> _generateRandomData() {
    final random = Random();
    final result = <FlSpot>[];

    double lastPrice = 100 + random.nextDouble() * 50;

    for (int i = 0; i < 20; i++) {
      final change = (random.nextDouble() - 0.5) * 10;
      lastPrice += change;
      if (lastPrice < 50) lastPrice = 50;
      result.add(FlSpot(i.toDouble(), lastPrice));
    }

    return result;
  }
}
