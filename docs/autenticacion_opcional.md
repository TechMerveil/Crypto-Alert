# Autenticación Opcional en CryptoAlert

## Enfoque de Implementación

En CryptoAlert implementaremos la autenticación con Firebase como una característica opcional, permitiendo que los usuarios puedan:

1. **Usar la aplicación sin registro**: Los datos se guardan localmente en el dispositivo
2. **Registrarse opcionalmente**: Para obtener beneficios adicionales como sincronización entre dispositivos

## Ventajas de la autenticación opcional

- **Menor fricción inicial**: Los usuarios pueden probar la app inmediatamente
- **Mayor retención**: Los usuarios no se ven obligados a crear una cuenta al principio
- **Conversión gradual**: Los usuarios pueden ver el valor antes de comprometerse con una cuenta
- **Incentivos para registrarse**: Se pueden ofrecer características premium a usuarios registrados

## Configuración en Firebase

1. Ve a [Firebase Console](https://console.firebase.google.com/) > Tu proyecto > Authentication
2. En la pestaña "Sign-in method", habilita los métodos deseados:
   - Email/Contraseña (recomendado como mínimo)
   - Google (fácil integración, alta conversión)
   - Otros métodos según preferencia (Apple, Facebook, etc.)
3. Configura el dominio autorizado para redirecciones (para auth web)
4. En la pestaña "Templates", personaliza los correos electrónicos de verificación, recuperación, etc.

## Implementación en la aplicación

### 1. Modelo de Usuario Anónimo/Registrado

```dart
class Usuario {
  final String? uid;          // null para usuarios no registrados
  final String deviceId;      // identificador único del dispositivo
  final bool isRegistered;    // si está registrado o es anónimo
  
  // Método para convertir usuario anónimo a registrado
  Future<Usuario> convertToRegistered(String email, String password) async {
    // implementación...
  }
}
```

### 2. Servicio de Autenticación

```dart
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final SharedPreferences _prefs;
  final String _deviceIdKey = "device_id";
  
  // Obtener o crear ID de dispositivo único
  Future<String> getDeviceId() async {
    String? deviceId = _prefs.getString(_deviceIdKey);
    if (deviceId == null) {
      deviceId = Uuid().v4(); // genera ID único
      await _prefs.setString(_deviceIdKey, deviceId);
    }
    return deviceId;
  }
  
  // Obtener usuario actual (registrado o anónimo)
  Future<Usuario> getCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    final deviceId = await getDeviceId();
    
    if (firebaseUser != null) {
      return Usuario(
        uid: firebaseUser.uid,
        deviceId: deviceId,
        isRegistered: true,
      );
    } else {
      return Usuario(
        uid: null,
        deviceId: deviceId,
        isRegistered: false,
      );
    }
  }
  
  // Registro con email y contraseña
  Future<Usuario> registerWithEmail(String email, String password) async {
    // implementación...
  }
  
  // Inicio de sesión con email y contraseña
  Future<Usuario> signInWithEmail(String email, String password) async {
    // implementación...
  }
  
  // Iniciar sesión con Google
  Future<Usuario> signInWithGoogle() async {
    // implementación...
  }
  
  // Cerrar sesión
  Future<void> signOut() async {
    // implementación...
  }
}
```

### 3. Servicio de Sincronización de Datos

```dart
class DataSyncService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService;
  
  // Sincronizar alertas si el usuario está registrado
  Future<void> syncAlerts(List<PriceAlert> alerts) async {
    final user = await _authService.getCurrentUser();
    
    if (user.isRegistered && user.uid != null) {
      // Guardar alertas en Firestore para el usuario actual
      await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('alerts')
        .get()
        .then((snapshot) async {
          // Lógica de sincronización...
        });
    }
  }
  
  // Obtener alertas sincronizadas del servidor
  Future<List<PriceAlert>> getCloudAlerts() async {
    final user = await _authService.getCurrentUser();
    
    if (user.isRegistered && user.uid != null) {
      // Obtener desde Firestore
      // implementación...
    }
    
    return []; // Retornar lista vacía si no hay datos sincronizados
  }
  
  // Migrar datos locales al crear una cuenta nueva
  Future<void> migrateLocalData(String newUserId) async {
    // implementación para migrar datos locales a la cuenta nueva
  }
}
```

## Estrategia de UI/UX

### Pantalla principal:
- Añadir botón discreto "Iniciar sesión" o "Registrarse" en la configuración
- Mensaje informativo sobre beneficios de registro (sin ser intrusivo)

### Incentivos para registro:
- Sincronización entre dispositivos
- Backup de alertas en la nube
- Posibilidad de más alertas simultáneas
- Notificaciones garantizadas

### Momentos para promocionar registro:
1. Después de crear 3-5 alertas
2. Al intentar crear alertas por encima del límite para usuarios no registrados
3. Banner discreto en pantalla de configuración
4. Opción al cerrar la aplicación (muy sutil, no intrusivo)

## Flujo de migración de datos

1. Usuario crea alertas sin estar registrado (almacenamiento local)
2. Usuario decide registrarse
3. Durante el proceso de registro:
   - Mostrar mensaje: "Encontramos X alertas en este dispositivo. ¿Deseas conservarlas en tu nueva cuenta?"
   - Si acepta, migrar datos locales a la cuenta en Firebase
4. Después del registro, las alertas se sincronizan automáticamente

## Consideraciones de implementación

1. **Almacenamiento local primero**: Siempre guardar cambios localmente primero, luego sincronizar
2. **Resolución de conflictos**: Implementar estrategia para manejar conflictos entre dispositivos
3. **Modo offline**: La app debe funcionar completamente sin conexión
4. **Límites claros**: Establecer límites para usuarios no registrados (ej: máximo 3 alertas activas)
5. **Analytics**: Medir tasas de conversión de anónimo a registrado

## Seguridad y Privacidad

1. **Política de privacidad**: Actualizar incluyendo información sobre datos de usuario
2. **Reglas de Firestore**: Configurar para que solo el propietario pueda acceder a sus datos
3. **Eliminación de cuenta**: Proporcionar opción para eliminar cuenta y todos los datos asociados 