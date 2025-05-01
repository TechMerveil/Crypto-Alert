import '../models/crypto.dart';
import '../models/candle_data.dart';

abstract class BinanceServiceInterface {
  Future<List<Crypto>> getTopCryptos({int count = 100});
  Future<Crypto> getCryptoDetails(String id);
  Future<List<CandleData>> getCandlestickData(String id, String interval);
  Stream<Crypto> subscribeToPriceUpdates(String id);
  void unsubscribeFromPriceUpdates(String id);
  void subscribeToAllPriceUpdates();
  void unsubscribeFromAllPriceUpdates();
  Stream<Map<String, Crypto>> get allPriceUpdates;
  Crypto? getLatestPrice(String id);
  void dispose();
}
