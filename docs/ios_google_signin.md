# Configuración de Google Sign-In para iOS

Después de haber añadido el archivo `GoogleService-Info.plist` a tu proyecto, sigue estos pasos para completar la configuración:

## Modificar Info.plist

1. **Abre el archivo Info.plist**:
   - Usando Xcode: Navega a `Runner > Info.plist`
   - O abre el archivo con un editor de texto: `crypto_alert/ios/Runner/Info.plist`

2. **Busca el valor REVERSED_CLIENT_ID**:
   - Abre el archivo `GoogleService-Info.plist`
   - Localiza la clave `REVERSED_CLIENT_ID`
   - Copia su valor (se verá algo como `com.googleusercontent.apps.123456789-abcdefg`)

3. **Añade el URL Scheme**:
   - Añade el siguiente código dentro de la sección `<dict>` principal en `Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>PEGA_AQUÍ_EL_REVERSED_CLIENT_ID</string>
        </array>
    </dict>
</array>
```

4. **Reemplaza `PEGA_AQUÍ_EL_REVERSED_CLIENT_ID` con el valor copiado en el paso 2**

## Verificar la configuración

Para asegurarte de que todo está configurado correctamente:

1. Comprueba que el archivo `GoogleService-Info.plist` está incluido en el proyecto
2. Verifica que el URL Scheme en `Info.plist` coincide con el valor de `REVERSED_CLIENT_ID`
3. Asegúrate de que las dependencias necesarias están instaladas en tu `pubspec.yaml`:

```yaml
dependencies:
  firebase_auth: ^x.x.x
  google_sign_in: ^x.x.x
```

Con estos pasos, la configuración de Google Sign-In para iOS debería estar completa. 