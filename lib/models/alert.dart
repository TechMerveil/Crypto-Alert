import 'package:uuid/uuid.dart';

class PriceAlert {
  final String id;
  final String cryptoId;
  final String cryptoSymbol;
  final String cryptoName;
  final double targetPrice;
  final AlertType type;
  final bool isActive;
  final String imageUrl;

  PriceAlert({
    String? id,
    required this.cryptoId,
    required this.cryptoSymbol,
    required this.cryptoName,
    required this.targetPrice,
    required this.type,
    this.isActive = true,
    this.imageUrl = '',
  }) : id = id ?? const Uuid().v4();

  factory PriceAlert.fromJson(Map<String, dynamic> json) {
    return PriceAlert(
      id: json['id'],
      cryptoId: json['cryptoId'],
      cryptoSymbol: json['cryptoSymbol'],
      cryptoName: json['cryptoName'],
      targetPrice: json['targetPrice']?.toDouble() ?? 0.0,
      type: AlertType.values.firstWhere(
        (type) => type.toString() == json['type'],
        orElse: () => AlertType.above,
      ),
      isActive: json['isActive'] ?? true,
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cryptoId': cryptoId,
      'cryptoSymbol': cryptoSymbol,
      'cryptoName': cryptoName,
      'targetPrice': targetPrice,
      'type': type.toString(),
      'isActive': isActive,
      'imageUrl': imageUrl,
    };
  }

  PriceAlert copyWith({
    String? id,
    String? cryptoId,
    String? cryptoSymbol,
    String? cryptoName,
    double? targetPrice,
    AlertType? type,
    bool? isActive,
    String? imageUrl,
  }) {
    return PriceAlert(
      id: id ?? this.id,
      cryptoId: cryptoId ?? this.cryptoId,
      cryptoSymbol: cryptoSymbol ?? this.cryptoSymbol,
      cryptoName: cryptoName ?? this.cryptoName,
      targetPrice: targetPrice ?? this.targetPrice,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

enum AlertType { above, below, exact }

extension AlertTypeExtension on AlertType {
  String get displayName {
    switch (this) {
      case AlertType.above:
        return "Cuando el precio suba de";
      case AlertType.below:
        return "Cuando el precio baje de";
      case AlertType.exact:
        return "Cuando el precio sea exactamente";
    }
  }
}
