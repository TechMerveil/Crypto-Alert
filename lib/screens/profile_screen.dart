import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../providers/user_data_provider.dart';
import '../models/user.dart';
import '../widgets/user_avatar.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _sendingVerificationEmail = false;
  bool _updatingProfilePhoto = false;
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _resendVerificationEmail(
    BuildContext context,
    AuthProvider authProvider,
  ) async {
    if (_sendingVerificationEmail) return;

    setState(() {
      _sendingVerificationEmail = true;
    });

    try {
      await authProvider.sendEmailVerification();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Email de vérification envoyé. Veuillez vérifier votre boîte de réception.',
            ),
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l\'envoi de l\'email: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _sendingVerificationEmail = false;
        });
      }
    }
  }

  Future<void> _pickAndUpdateProfileImage(
    BuildContext context,
    AuthProvider authProvider,
  ) async {
    if (_updatingProfilePhoto) return;

    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile == null) {
        // El usuario canceló la selección
        return;
      }

      setState(() {
        _updatingProfilePhoto = true;
      });

      final File imageFile = File(pickedFile.path);
      final success = await authProvider.updateProfilePhoto(imageFile);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Photo de profil mise à jour avec succès.'),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur: ${authProvider.errorMessage}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _updatingProfilePhoto = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final User? user = authProvider.user;

          if (user == null) {
            // Si no hay usuario autenticado, mostrar botón para iniciar sesión
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Vous n\'êtes pas connecté',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    child: const Text('Se connecter'),
                  ),
                ],
              ),
            );
          }

          // Usuario autenticado, mostrar información del perfil
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),

                // Foto de perfil con opción para cambiarla
                GestureDetector(
                  onTap:
                      _updatingProfilePhoto
                          ? null
                          : () =>
                              _pickAndUpdateProfileImage(context, authProvider),
                  child: Stack(
                    children: [
                      // Avatar con foto o iniciales
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withAlpha(51),
                        ),
                        child: UserAvatar(
                          displayName: user.displayName,
                          photoUrl: user.photoUrl,
                          size: 120,
                        ),
                      ),

                      // Indicador de carga superpuesto durante la actualización
                      if (_updatingProfilePhoto)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(102),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                      // Icono de cámara para indicar que se puede cambiar
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Texto de ayuda para cambiar foto
                Text(
                  'Touchez pour changer la photo',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),

                const SizedBox(height: 16),

                // Nombre del usuario
                Text(
                  'Bienvenue, ${user.displayName}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 10),

                // Correo electrónico
                Text(
                  user.email,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),

                const SizedBox(height: 8),

                // Badge de verificación de email con acción
                if (user.emailVerified)
                  Chip(
                    label: const Text('Email vérifié'),
                    avatar: const Icon(
                      Icons.verified,
                      color: Colors.green,
                      size: 18,
                    ),
                    backgroundColor: Colors.green.withAlpha(26),
                  )
                else
                  InkWell(
                    onTap:
                        _sendingVerificationEmail
                            ? null
                            : () =>
                                _resendVerificationEmail(context, authProvider),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      child: Column(
                        children: [
                          Chip(
                            label: Text(
                              _sendingVerificationEmail
                                  ? 'Envoi en cours...'
                                  : 'Email non vérifié',
                            ),
                            avatar: Icon(
                              _sendingVerificationEmail
                                  ? Icons.hourglass_top
                                  : Icons.warning,
                              color: Colors.orange,
                              size: 18,
                            ),
                            backgroundColor: Colors.orange.withAlpha(26),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Cliquez pour renvoyer l\'email de vérification',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Un email avec un lien de vérification a été envoyé à votre adresse email. '
                            'Veuillez vérifier votre boîte de réception et cliquer sur le lien pour activer votre compte.',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 40),

                // Información adicional
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const ListTile(
                        leading: Icon(Icons.account_circle),
                        title: Text('Informations du compte'),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.calendar_today),
                        title: const Text('Membre depuis'),
                        subtitle: Text(
                          '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}',
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.notifications),
                        title: const Text('Notifications'),
                        subtitle: Text(
                          user.preferences['notifications'] == true
                              ? 'Activées'
                              : 'Désactivées',
                        ),
                        trailing: Switch(
                          value: user.preferences['notifications'] == true,
                          onChanged: (value) {
                            // Usar UserDataProvider para guardar preferencias
                            final userDataProvider =
                                Provider.of<UserDataProvider>(
                                  context,
                                  listen: false,
                                );
                            final Map<String, dynamic> updatedPreferences = {
                              ...user.preferences ?? {},
                            };
                            updatedPreferences['notifications'] = value;

                            userDataProvider
                                .saveUserPreferences(
                                  user.id,
                                  updatedPreferences,
                                )
                                .then((success) {
                                  if (success) {
                                    // No es necesario hacer nada, el provider manejará la notificación
                                  } else {
                                    // Mostrar error si falla
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Erreur: ${userDataProvider.errorMessage}',
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                });
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Botón de cierre de sesión
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await authProvider.signOut();
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Déconnexion'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
