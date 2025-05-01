import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../privacy_policy_screen.dart';
import '../security/two_factor_auth_screen.dart';
import '../../services/encryption_service.dart';

class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({Key? key}) : super(key: key);

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final EncryptionService _encryptionService = EncryptionService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeEncryption();
  }

  Future<void> _initializeEncryption() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _encryptionService.init();
    } catch (e) {
      // Ignorar errores por ahora
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final isLoggedIn = user != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Sécurité et confidentialité')),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Estado de seguridad
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  isLoggedIn
                                      ? Icons.verified_user
                                      : Icons.security,
                                  size: 32,
                                  color:
                                      isLoggedIn ? Colors.green : Colors.orange,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'État de sécurité',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color:
                                              isLoggedIn
                                                  ? Colors.green
                                                  : Colors.orange,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        isLoggedIn
                                            ? 'Compte sécurisé'
                                            : 'Non connecté',
                                        style: TextStyle(
                                          color:
                                              isLoggedIn
                                                  ? Colors.green
                                                  : Colors.orange,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (isLoggedIn) ...[
                              const SizedBox(height: 16),
                              const Text('Compte connecté:'),
                              Text(
                                user.email ?? 'Sans email',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Sección de autenticación
                    const Text(
                      'Authentification',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    ListTile(
                      leading: const Icon(Icons.password),
                      title: const Text('Mot de passe'),
                      subtitle: const Text('Modifier votre mot de passe'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      enabled: isLoggedIn,
                      onTap: isLoggedIn ? _showChangePasswordDialog : null,
                    ),
                    const Divider(),

                    ListTile(
                      leading: const Icon(Icons.security),
                      title: const Text(
                        'Authentification à deux facteurs (2FA)',
                      ),
                      subtitle: const Text(
                        'Ajouter une couche de sécurité supplémentaire',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      enabled: isLoggedIn,
                      onTap:
                          isLoggedIn
                              ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) =>
                                            const TwoFactorAuthScreen(),
                                  ),
                                );
                              }
                              : null,
                    ),
                    const Divider(),

                    // Sección de privacidad de datos
                    const SizedBox(height: 24),
                    const Text(
                      'Confidentialité des données',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    ListTile(
                      leading: const Icon(Icons.privacy_tip),
                      title: const Text('Politique de confidentialité'),
                      subtitle: const Text(
                        'Comment nous utilisons vos données',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PrivacyPolicyScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(),

                    ListTile(
                      leading: const Icon(Icons.delete_forever),
                      title: const Text('Supprimer mon compte'),
                      subtitle: const Text(
                        'Supprimer toutes vos données de notre système',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      enabled: isLoggedIn,
                      onTap: isLoggedIn ? _showDeleteAccountDialog : null,
                    ),
                    const Divider(),

                    // Información general sobre seguridad
                    const SizedBox(height: 24),
                    const Text(
                      'Informations sur la sécurité',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _SecurityInfoCard(
                      icon: Icons.lock,
                      title: 'Cryptage des données',
                      description:
                          'Toutes vos données sensibles sont cryptées en utilisant des normes de cryptage avancées (AES-256).',
                    ),

                    _SecurityInfoCard(
                      icon: Icons.security,
                      title: 'Protection par mot de passe',
                      description:
                          'Vos mots de passe ne sont jamais stockés en clair, ils sont hachés en utilisant des algorithmes sécurisés.',
                    ),

                    _SecurityInfoCard(
                      icon: Icons.verified_user,
                      title: 'Conformité RGPD',
                      description:
                          'Notre application est conforme au Règlement Général sur la Protection des Données (RGPD) de l\'UE.',
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
    );
  }

  void _showChangePasswordDialog() {
    final TextEditingController currentPasswordController =
        TextEditingController();
    final TextEditingController newPasswordController = TextEditingController();
    final TextEditingController confirmPasswordController =
        TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Changer le mot de passe'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: currentPasswordController,
                  decoration: const InputDecoration(
                    labelText: 'Mot de passe actuel',
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: newPasswordController,
                  decoration: const InputDecoration(
                    labelText: 'Nouveau mot de passe',
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: confirmPasswordController,
                  decoration: const InputDecoration(
                    labelText: 'Confirmer le nouveau mot de passe',
                  ),
                  obscureText: true,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                final newPassword = newPasswordController.text;
                final confirmPassword = confirmPasswordController.text;

                if (newPassword != confirmPassword) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Les mots de passe ne correspondent pas'),
                    ),
                  );
                  return;
                }

                try {
                  // Re-autenticar al usuario
                  final credential = EmailAuthProvider.credential(
                    email: _auth.currentUser!.email!,
                    password: currentPasswordController.text,
                  );

                  await _auth.currentUser!.reauthenticateWithCredential(
                    credential,
                  );
                  await _auth.currentUser!.updatePassword(newPassword);

                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Mot de passe modifié avec succès'),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: ${e.toString()}')),
                  );
                }
              },
              child: const Text('Confirmer'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Supprimer le compte'),
          content: const Text(
            'Êtes-vous sûr de vouloir supprimer votre compte? Cette action est irréversible et toutes vos données seront définitivement supprimées.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                // Aquí iría la lógica para eliminar la cuenta
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Fonctionnalité non implémentée'),
                  ),
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }
}

class _SecurityInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _SecurityInfoCard({
    Key? key,
    required this.icon,
    required this.title,
    required this.description,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 24, color: Theme.of(context).primaryColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(description, style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
