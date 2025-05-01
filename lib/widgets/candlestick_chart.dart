import 'package:flutter/material.dart';
import 'package:candlesticks/candlesticks.dart';
import '../models/candle_data.dart';

class CandlestickChart extends StatelessWidget {
  final List<CandleData> candles;
  final bool isLoading;
  final String interval;
  final Function(String) onIntervalChange;

  const CandlestickChart({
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

    // Convertir nuestro modelo CandleData al formato que espera la biblioteca candlesticks
    final candleData =
        candles.map((candle) {
          return Candle(
            date: DateTime.fromMillisecondsSinceEpoch(candle.timestamp),
            high: candle.high,
            low: candle.low,
            open: candle.open,
            close: candle.close,
            volume: candle.volume,
          );
        }).toList();

    return Column(
      children: [
        _buildIntervalSelector(),
        Expanded(
          child: Candlesticks(
            candles: candleData,
            actions: [
              ToolBarAction(
                onPressed: () {},
                child: const Icon(Icons.more_vert),
              ),
            ],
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
