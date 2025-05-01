# Configuración de Autenticación Google en Firebase

## Obtención de Huellas SHA-1

> **Nota importante**: Las huellas SHA-1 son requeridas ÚNICAMENTE para plataformas Android. iOS utiliza un sistema diferente basado en el Bundle ID.

### Para entorno de desarrollo

En Windows (PowerShell):

```bash
keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

En Windows (CMD):

```bash
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

En macOS/Linux:

```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

### Para entorno de producción

> **¿Es necesario crear la keystore de producción ahora?** No es imprescindible durante la fase de desarrollo. Solo será necesaria cuando estés preparando la aplicación para su publicación en Google Play. Sin embargo, es recomendable planificarla con anticipación para evitar problemas de último momento.

Si ya tienes un keystore para firmar tu aplicación:

```bash
keytool -list -v -keystore ruta/a/tu/keystore.jks -alias tu_alias
```

Si necesitas crear un nuevo keystore para producción:

```bash
keytool -genkey -v -keystore crypto_alert.keystore -alias crypto_alert -keyalg RSA -keysize 2048 -validity 10000
```

## Agregar la huella SHA-1 a Firebase

1. Ve a la [Firebase Console](https://console.firebase.google.com/)
2. Selecciona tu proyecto
3. Haz clic en el ícono ⚙️ (Configuración) en la parte superior izquierda
4. Ve a "Configuración del proyecto" > "Tus aplicaciones"
5. Selecciona tu aplicación Android (o agrega una nueva si aún no lo has hecho)
6. En la sección "Huella digital del certificado SHA", haz clic en "Añadir huella digital"
7. Pega la huella SHA-1 que obtuviste
8. Guarda los cambios

## Configuración específica para iOS

Para iOS, la configuración de autenticación con Google en Firebase **no requiere huellas SHA-1**. En su lugar:

1. Registra tu aplicación iOS en Firebase usando el Bundle ID correcto
2. Descarga el archivo `GoogleService-Info.plist`
3. Añade este archivo a tu proyecto iOS (generalmente arrastrándolo a Xcode en la carpeta Runner)
4. Configura URL Schemes en Info.plist para manejar la redirección de Google Sign-In
5. Asegúrate de que tu app tenga habilitada la capacidad "Sign in with Apple" en Xcode

## Solución de problemas comunes

### Error: "Google Sign In requires a SHA1"

Este error aparece cuando intentas usar la autenticación de Google sin haber agregado la huella SHA-1 a Firebase.

**Solución**: Agrega la huella SHA-1 de desarrollo y de producción como se indicó arriba.

### Error: "The client ID contained in the token [CLIENT_ID] does not match the registered client ID"

Este error ocurre cuando la huella SHA-1 usada para firmar la aplicación no coincide con la registrada en Firebase.

**Solución**:
1. Verifica que estás usando el keystore correcto para firmar
2. Asegúrate de que la huella SHA-1 de ese keystore esté registrada en Firebase
3. Descarga el archivo `google-services.json` actualizado y reemplaza el existente en tu proyecto

### Error: "The application is not authorized to perform the authenticated action"

Este error puede ocurrir si no has configurado correctamente la API de Google Sign-In.

**Solución**:
1. Ve a la [Google Cloud Console](https://console.cloud.google.com/)
2. Selecciona tu proyecto (el mismo que usas para Firebase)
3. Ve a "API y servicios" > "Credenciales"
4. Verifica que las "Huellas digitales de certificado SHA-1" estén configuradas correctamente
5. Asegúrate de que la API de Google Sign-In esté habilitada

## Nuestra huella SHA-1 de desarrollo

```
67:E8:BB:A3:0C:39:2C:B0:E7:E0:14:AA:5B:BA:73:AA:33:05:AD:4C
```

## Dependencias necesarias

Asegúrate de tener en tu `pubspec.yaml`:

```yaml
dependencies:
  firebase_core: ^x.x.x
  firebase_auth: ^x.x.x
  google_sign_in: ^x.x.x
```

## Configuración en el código

### Inicialización de Firebase

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### Implementación de inicio de sesión con Google

```dart
Future<UserCredential?> signInWithGoogle() async {
  try {
    // Iniciar el flujo de autenticación
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    
    // Obtener detalles de autenticación del usuario
    final GoogleSignInAuthentication? googleAuth = await googleUser?.authentication;
    
    if (googleAuth?.accessToken == null || googleAuth?.idToken == null) {
      return null;
    }
    
    // Crear credencial
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth?.accessToken,
      idToken: googleAuth?.idToken,
    );
    
    // Iniciar sesión con Firebase
    return await FirebaseAuth.instance.signInWithCredential(credential);
  } catch (e) {
    debugPrint('Error en signInWithGoogle: $e');
    return null;
  }
}
```

## Recursos adicionales

- [Documentación de Firebase sobre autenticación con Google](https://firebase.google.com/docs/auth/android/google-signin)
- [Guía de Flutter para integración con Firebase](https://firebase.flutter.dev/docs/auth/social)
- [Plugin Flutter google_sign_in](https://pub.dev/packages/google_sign_in) 