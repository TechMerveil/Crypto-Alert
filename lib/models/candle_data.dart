class CandleData {
  final int timestamp;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;

  CandleData({
    required this.timestamp,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  // Convertir a formato compatible con la biblioteca candlesticks
  Map<String, dynamic> toJson() {
    return {
      'time': timestamp,
      'open': open,
      'high': high,
      'low': low,
      'close': close,
      'volume': volume,
    };
  }

  // Crear desde datos JSON
  factory CandleData.fromJson(Map<String, dynamic> json) {
    return CandleData(
      timestamp: json['time'] as int,
      open: json['open'] as double,
      high: json['high'] as double,
      low: json['low'] as double,
      close: json['close'] as double,
      volume: json['volume'] as double,
    );
  }

  // Método para crear una copia con valores actualizados
  CandleData copyWith({
    int? timestamp,
    double? open,
    double? high,
    double? low,
    double? close,
    double? volume,
  }) {
    return CandleData(
      timestamp: timestamp ?? this.timestamp,
      open: open ?? this.open,
      high: high ?? this.high,
      low: low ?? this.low,
      close: close ?? this.close,
      volume: volume ?? this.volume,
    );
  }
}
