# DOCUMENTO DE CORRECCIONES: CRYPTO ALERT TURBO

## 0. Cambio de nombre de la aplicación
- **Cambio**: De "Crypto Alert" a "Crypto Alert Turbo"
- **Archivos a modificar**:
  - Android: `android/app/src/main/AndroidManifest.xml`
  - iOS: `ios/Runner/Info.plist` (CFBundleName, CFBundleDisplayName)
  - Flutter: `lib/main.dart` (título de MaterialApp)
  - Recursos de texto localizados en carpeta `l10n`

## 1. Problemas de rendimiento en arranque

### 1.a. Tiempo de arranque inicial (2-3 segundos) ✓
- Ya optimizado correctamente con la carga diferida de servicios

### 1.b. Bloqueo de scrolling (30 segundos) ❌
- **Causa**: La carga de datos de Binance bloquea el hilo principal
- **Solución**: 
  ```dart
  // En CryptoProvider:
  Future<void> _initializeWithPriority() async {
    // Cargar caché inmediatamente en un aislado (isolate)
    await compute(_loadCacheInBackground, null);
    
    // Establecer un temporizador para desbloquear UI si la API tarda
    Timer(const Duration(milliseconds: 300), () {
      if (!_initialized) {
        _cryptos = _cachedCryptos;
        _loading = false;
        _initialized = true;
        notifyListeners();
      }
    });
    
    // Mostrar indicador visual de carga en la lista mientras se actualiza
    _showLoadingIndicator = true;
    notifyListeners();
    
    // Realizar llamada API en segundo plano
    unawaited(_fetchBinanceData().then((_) {
      _showLoadingIndicator = false;
      notifyListeners();
    }));
  }
  ```

## 2. Inconsistencia de idiomas

- **Problema**: Mezcla de inglés, francés y español en la interfaz
- **Solución**: 
  1. Revisar y completar archivos de localización:
     - `app_es.arb`
     - `app_fr.arb`
     - `app_en.arb`
  2. Eliminar cadenas hardcodeadas en:
     - `lib/screens/*.dart`
     - `lib/widgets/*.dart`
  3. Usar exclusivamente `AppLocalizations.of(context)!.stringKey` para textos
  4. Implementar detección automática del idioma del sistema

## 3. Descripción de código en selector de monedas

- **Ubicación**: `lib/screens/settings/currency_settings.dart`
- **Corrección**: 
  ```dart
  // Reemplazar líneas como esta:
  Text('string from function'),
  
  // Con código localizado:
  Text(AppLocalizations.of(context)!.currencySelectionHint),
  ```

## 4. Estancamiento en pull-to-refresh

- **Causa**: Similar al punto 1.b - operación de red síncrona
- **Solución**: 
  ```dart
  Future<void> refreshData() async {
    _refreshing = true;
    notifyListeners();
    
    // Actualizar UI inmediatamente con datos de caché mientras
    // cargamos datos frescos en segundo plano
    _fetchDataInBackground().then((_) {
      _refreshing = false;
      notifyListeners();
    }).catchError((e) {
      _error = e.toString();
      _refreshing = false;
      notifyListeners();
    });
    
    // Desbloqueamos UI tras corto tiempo si API tarda
    await Future.delayed(const Duration(milliseconds: 300));
    if (_refreshing) {
      _refreshing = false;
      notifyListeners();
    }
  }
  ```

## 5. Actualización de precios limitada

- **Problema**: Precios actualizados solo al tocar individualmente una cripto
- **Solución**: Implementar WebSocket global para todas las criptomonedas:
  ```dart
  // En BinanceService:
  void subscribeToAllPriceUpdates() {
    // Usar websocket con multiplexación '@bookTicker'
    final wsUrl = '$_websocketBaseUrl/!ticker@arr';
    _globalWebSocket = WebSocketChannel.connect(Uri.parse(wsUrl));
    
    _globalWebSocket.stream.listen((message) {
      final data = json.decode(message);
      if (data is List) {
        for (final ticker in data) {
          final symbol = ticker['s'];
          if (symbol.endsWith('USDT')) {
            final baseSymbol = symbol.replaceAll('USDT', '');
            final price = double.tryParse(ticker['c']) ?? 0.0;
            final change = double.tryParse(ticker['P']) ?? 0.0;
            
            // Notificar a los listeners sobre el cambio de precio
            _updatePrice(baseSymbol.toLowerCase(), price, change);
          }
        }
      }
    }, onError: (e) {
      debugPrint('Error en WebSocket: $e');
      // Reconectar después de un tiempo
      Future.delayed(Duration(seconds: 5), () => subscribeToAllPriceUpdates());
    });
  }
  ```

## 6. Texto de código visible

- **Ubicación**: 
  - `notification_settings.dart`: Información sobre token FCM
  - `sort_settings.dart`: Strings de función como texto
- **Corrección**: 
  1. Eliminar sección de token FCM o hacerla solo visible en modo desarrollador
  2. Reemplazar textos hardcodeados con valores localizados

## 7. Función de comentarios no funcional

- **Causa**: Error en `feedback_service.dart` - falla en conexión con backend
- **Solución**: 
  1. Implementar almacenamiento local temporal para feedback:
     ```dart
     Future<bool> submitFeedback(FeedbackData feedback) async {
       try {
         // Intentar enviar al backend
         final success = await _submitToBackend(feedback);
         if (success) return true;
         
         // Si falla, guardar localmente para envío posterior
         final feedbacks = await _getStoredFeedbacks();
         feedbacks.add(feedback);
         await _storeFeedbacks(feedbacks);
         return true;
       } catch (e) {
         debugPrint('Error al enviar feedback: $e');
         return false;
       }
     }
     ```
  2. Implementar sincronización periódica de feedback almacenado localmente

## 8. Cambio de descripción "Acerca de"

- **Ubicación**: `lib/screens/about_screen.dart`
- **Corrección**: 
  ```dart
  Text(
    AppLocalizations.of(context)!.appDescription,
    // O directamente:
    // 'Una app para seguir el precio de tus criptomonedas favoritas'
  ),
  ```

## 9. Fotos de perfil con rostros

- **Problema**: Uso de avatares generados con rostros humanos (problemas de privacidad)
- **Solución**: Implementar avatares con iniciales:
  ```dart
  Widget buildUserAvatar(String displayName) {
    final initials = displayName.isNotEmpty 
      ? displayName.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase()
      : '?';
      
    return CircleAvatar(
      backgroundColor: Colors.primaries[
        displayName.hashCode % Colors.primaries.length],
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white, 
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
      ),
    );
  }
  ```

## 10. Error Firebase Storage

- **Causa**: Configuración incorrecta o ausencia de reglas de Storage
- **Solución**: 
  1. Configurar Firebase Storage correctamente:
     - Crear bucket apropiado
     - Establecer reglas de seguridad para permitir subidas autenticadas
  2. Alternativa: Solución local para perfiles:
     ```dart
     Future<String> saveProfileImage(File imageFile) async {
       final appDir = await getApplicationDocumentsDirectory();
       final filename = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
       final savedImage = await imageFile.copy('${appDir.path}/$filename');
       return savedImage.path;
     }
     ```

## 11. Sonidos personalizados en modo silencio

- **Implementación**: Usar audio con modo crítico:
  ```dart
  // En NotificationService:
  Future<void> playAlertSound() async {
    // Para Android:
    if (Platform.isAndroid) {
      final audioManager = AndroidAudioManager.instance;
      await audioManager.setAttributes(
        const AndroidAudioAttributes(
          usage: AndroidAudioUsage.alarm,
          contentType: AndroidAudioContentType.sonification,
          flags: [AndroidAudioFlag.bypassMute, AndroidAudioFlag.bypassDoNotDisturb],
        ),
      );
      await audioManager.play('notification_sound.mp3');
    }
    
    // Para iOS:
    if (Platform.isIOS) {
      final audioSession = AVAudioSession.sharedInstance();
      await audioSession.setCategory(
        AVAudioSessionCategory.playback,
        options: [AVAudioSessionCategoryOption.mixWithOthers],
      );
      await audioSession.setActive(true);
      await audioPlayer.play('notification_sound.mp3');
    }
  }
  ```

## 12. Desfase entre precio y gráfico

- **Problema**: El gráfico mostrado es más antiguo que el precio actual
- **Causa**: Los datos del gráfico y los precios actuales se cargan de forma independiente
- **Solución**:
  ```dart
  // En CryptoDetailScreen:
  Future<void> _loadData() async {
    setState(() => _loading = true);
    
    try {
      // Cargar datos del precio y del gráfico simultáneamente
      final results = await Future.wait([
        _cryptoProvider.getCryptoDetails(_cryptoId),
        _binanceService.getCandlestickData(_cryptoId, _selectedInterval),
      ]);
      
      // Asegurar que los últimos datos del gráfico coincidan con el precio actual
      final crypto = results[0] as Crypto;
      final candles = results[1] as List<CandleData>;
      
      // Si hay diferencia, ajustar el último valor del gráfico
      if (candles.isNotEmpty) {
        final lastCandle = candles.last;
        if (lastCandle.close != crypto.currentPrice) {
          candles.last = lastCandle.copyWith(close: crypto.currentPrice);
        }
      }
      
      setState(() {
        _crypto = crypto;
        _candleData = candles;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }
  ```

## 13. Renombrar la app a "Crypto Alert Turbo"

- **Cambios necesarios**:
  
  1. **Android**:
     ```xml
     <!-- AndroidManifest.xml -->
     <application
         android:label="Crypto Alert Turbo"
         ... >
     ```
  
  2. **iOS**:
     ```xml
     <!-- Info.plist -->
     <key>CFBundleName</key>
     <string>Crypto Alert Turbo</string>
     <key>CFBundleDisplayName</key>
     <string>Crypto Alert Turbo</string>
     ```
  
  3. **Flutter**:
     ```dart
     // main.dart
     return MaterialApp(
       title: 'Crypto Alert Turbo',
       ...
     );
     ```
  
  4. **Localización**:
     ```json
     // app_en.arb
     "appName": "Crypto Alert Turbo",
     
     // app_es.arb
     "appName": "Crypto Alert Turbo",
     
     // app_fr.arb
     "appName": "Crypto Alert Turbo"
     ```
  
  5. **Splash Screen y recursos**:
     - Actualizar imágenes de splash con nuevo nombre
     - Actualizar iconos si contienen texto del nombre 