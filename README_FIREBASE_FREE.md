# Guía para mantenerse en el plan gratuito de Firebase

Este documento explica cómo configurar la aplicación Crypto Alert para mantenerse dentro de los límites del plan gratuito de Firebase.

## ¿Por qué estos cambios?

Firebase Firestore tiene límites estrictos en su plan gratuito (Spark):
- 1 GiB de almacenamiento
- 50K lecturas por día
- 20K escrituras por día
- 20K eliminaciones por día

Cuando se exceden estos límites, Firebase te invita a cambiar al plan Blaze (pago por uso).

## Nuestra solución

Hemos implementado una estrategia híbrida que utiliza:

1. **Firebase Realtime Database** en lugar de Firestore
   - Plan gratuito más generoso (1GB de almacenamiento)
   - Más económico a escala

2. **Caché local agresivo**
   - Todas las lecturas pasan primero por el caché local
   - Caché válido durante 2 horas por defecto
   - Reduce considerablemente las operaciones de lectura/escritura remotas

3. **SharedPreferences para datos no críticos**
   - Las alertas, preferencias y ciertos datos de usuario se almacenan localmente
   - Los datos importantes se sincronizan con la base de datos remota cuando es posible

## Límites del plan gratuito de Firebase Realtime Database

- 1 GB de almacenamiento
- 100 conexiones simultáneas
- 10 GB de transferencia de datos por mes

## Configuración y uso

1. La aplicación utiliza automáticamente la estrategia optimizada.
2. Los datos se leen primero desde la caché local.
3. Las actualizaciones se aplican localmente de inmediato y luego se sincronizan en segundo plano.
4. En caso de fallo de conexión, la aplicación continúa funcionando con los datos en caché.

## Desactivar funcionalidades costosas

Algunas funcionalidades pueden consumir más recursos:

1. **Escuchas en tiempo real**
   - Utiliza `listenToData()` con moderación
   - Prefiere consultas puntuales con `getData()`

2. **Almacenamiento de imágenes**
   - Limita la subida de fotos de perfil voluminosas
   - Las imágenes se almacenan en Firebase Storage (que tiene su propia cuota gratuita de 5GB)

## Monitoreo del uso

Puedes monitorear tu uso de Firebase:

1. Accede a la [Consola de Firebase](https://console.firebase.google.com/)
2. Selecciona tu proyecto
3. Ve a "Usage and billing" para ver tus estadísticas de uso actuales

## ¿Qué hacer si alcanzas los límites?

1. Aumenta la duración de validez de la caché (`_cacheDuration` en `DatabaseService`)
2. Reduce la frecuencia de actualizaciones
3. Considera el uso completamente offline para ciertas funcionalidades

## Implementación técnica

Los archivos clave que hemos modificado son:
1. `database_service.dart` - Nuevo servicio que usa Realtime Database con caché agresivo
2. `alert_service.dart` - Optimizado para usar SharedPreferences exclusivamente 
3. `user_data_provider.dart` - Provider que maneja datos de usuario con caché local
4. `main.dart` - Configuración inicial para habilitar persistencia offline

Puedes ajustar estos parámetros según tus necesidades específicas. 