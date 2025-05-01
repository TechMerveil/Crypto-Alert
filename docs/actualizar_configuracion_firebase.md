# Actualización de configuración para Google Sign-In

Después de activar Google Sign-In en Firebase, se crean automáticamente clientes OAuth que deben ser incorporados a tu aplicación. Es necesario descargar y reemplazar los archivos de configuración para que la autenticación funcione correctamente.

## Paso 1: Descargar los archivos de configuración actualizados

1. Ve a la [Firebase Console](https://console.firebase.google.com/) y selecciona tu proyecto
2. Haz clic en el ícono ⚙️ (Configuración) en la parte superior izquierda
3. Ve a "Configuración del proyecto" > "Tus aplicaciones"

### Para Android:
4. Selecciona tu aplicación Android
5. Haz clic en el botón "google-services.json" para descargar el archivo actualizado

### Para iOS:
4. Selecciona tu aplicación iOS
5. Haz clic en el botón "GoogleService-Info.plist" para descargar el archivo actualizado

## Paso 2: Reemplazar los archivos en tu proyecto Flutter

### Para Android:
1. Coloca el archivo `google-services.json` descargado en:
   ```
   [proyecto_flutter]/android/app/
   ```
2. Reemplaza el archivo existente si ya había uno

### Para iOS:
1. Abre tu proyecto en Xcode:
   ```
   cd ios
   open Runner.xcworkspace
   ```
2. Arrastra el archivo `GoogleService-Info.plist` descargado al navegador de proyecto en Xcode
3. Selecciona:
   - "Copy items if needed"
   - Añadir a targets: "Runner"
4. Haz clic en "Finish"

## Paso 3: Verificar la configuración

Para asegurarte de que los archivos se han actualizado correctamente:

### Android:
Verifica que el archivo `google-services.json` contenga las entradas correspondientes a Google Sign-In. Debe incluir una entrada similar a:

```json
"oauth_client": [
  {
    "client_id": "123456789-abcdefghijklmnopqrstuvwxyz.apps.googleusercontent.com",
    "client_type": 1,
    "android_info": {
      "package_name": "com.example.cryptoalert",
      "certificate_hash": "67:E8:BB:A3:0C:39:2C:B0:E7:E0:14:AA:5B:BA:73:AA:33:05:AD:4C"
    }
  },
  {
    "client_id": "123456789-differenthashhere.apps.googleusercontent.com",
    "client_type": 3
  }
]
```

### iOS:
Verifica que el archivo `GoogleService-Info.plist` contenga la clave `REVERSED_CLIENT_ID` que se utilizará para las redirecciones de autenticación.

## Paso 4: Configuración adicional para iOS

Para iOS, hay un paso adicional necesario para manejar las redirecciones de Google Sign-In:

1. Abre el archivo `ios/Runner/Info.plist`
2. Añade lo siguiente dentro de la etiqueta `<dict>`:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <!-- Reemplaza REVERSED_CLIENT_ID con el valor exacto de tu GoogleService-Info.plist -->
      <string>com.googleusercontent.apps.123456789-abcdefghijklmnopqrstuvwxyz</string>
    </array>
  </dict>
</array>
```

> **Importante**: Reemplaza la cadena del URL Scheme con el valor exacto de la clave `REVERSED_CLIENT_ID` de tu archivo `GoogleService-Info.plist`.

## Paso 5: Ejecutar la aplicación

Después de reemplazar los archivos y realizar la configuración adicional, ejecuta la aplicación para verificar que todo funciona correctamente:

```bash
flutter run
```

Si la configuración es correcta, deberías poder utilizar Google Sign-In en tu aplicación sin problemas.

## Solución de problemas

Si encuentras errores después de actualizar los archivos de configuración:

1. **Limpia la caché de Flutter**:
   ```bash
   flutter clean
   flutter pub get
   ```

2. **Verifica las dependencias en pubspec.yaml**:
   ```yaml
   dependencies:
     firebase_core: ^x.x.x
     firebase_auth: ^x.x.x
     google_sign_in: ^x.x.x
   ```

3. **Comprueba los logs** durante la ejecución de la aplicación para identificar posibles errores de configuración

4. **Android**: Asegúrate de que la huella SHA-1 utilizada para generar el `google-services.json` coincide con la que utilizas para firmar la aplicación (debug o release)

5. **iOS**: Verifica que el `REVERSED_CLIENT_ID` en `Info.plist` coincide exactamente con el valor en `GoogleService-Info.plist` 