import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/candle_data.dart';

class LineChartWidget extends StatelessWidget {
  final List<CandleData> candles;
  final bool isLoading;
  final String interval;
  final Function(String) onIntervalChange;

  const LineChartWidget({
    Key? key,
    required this.candles,
    this.isLoading = false,
    required this.interval,
    required this.onIntervalChange,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (candles.isEmpty) {
      return const Center(child: Text('No hay datos disponibles'));
    }

    // Convertir los datos de velas a puntos para el gráfico de línea
    final spots =
        candles.asMap().entries.map((entry) {
          return FlSpot(entry.key.toDouble(), entry.value.close);
        }).toList();

    // Encontrar los valores mínimo y máximo para el eje Y
    final minY = spots.map((spot) => spot.y).reduce((a, b) => a < b ? a : b);
    final maxY = spots.map((spot) => spot.y).reduce((a, b) => a > b ? a : b);
    final padding = (maxY - minY) * 0.1; // 10% de padding

    return Column(
      children: [
        _buildIntervalSelector(),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                minY: minY - padding,
                maxY: maxY + padding,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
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
          ),
        ),
      ],
    );
  }

  Widget _buildIntervalSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _intervalButton('1m', '1m'),
            _intervalButton('5m', '5m'),
            _intervalButton('15m', '15m'),
            _intervalButton('1h', '1h'),
            _intervalButton('4h', '4h'),
            _intervalButton('1d', '1d'),
            _intervalButton('1w', '1w'),
          ],
        ),
      ),
    );
  }

  Widget _intervalButton(String text, String value) {
    final isSelected = interval == value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: InkWell(
        onTap: () => onIntervalChange(value),
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue.withAlpha(51) : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.grey.shade300,
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isSelected ? Colors.blue : Colors.grey.shade600,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
