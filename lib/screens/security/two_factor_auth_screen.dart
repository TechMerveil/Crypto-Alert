import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../services/two_factor_auth_service.dart';

class TwoFactorAuthScreen extends StatefulWidget {
  const TwoFactorAuthScreen({Key? key}) : super(key: key);

  @override
  State<TwoFactorAuthScreen> createState() => _TwoFactorAuthScreenState();
}

class _TwoFactorAuthScreenState extends State<TwoFactorAuthScreen> {
  final TwoFactorAuthService _twoFactorService = TwoFactorAuthService();
  bool _isLoading = false;
  bool _is2faEnabled = false;
  String? _secret;
  List<String> _backupCodes = [];

  @override
  void initState() {
    super.initState();
    _loadTwoFactorState();
  }

  Future<void> _loadTwoFactorState() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final enabled = await _twoFactorService.isTwoFactorEnabled();

      setState(() {
        _is2faEnabled = enabled;
        _isLoading = false;
      });

      if (enabled) {
        _loadBackupCodes();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog('Error', e.toString());
    }
  }

  Future<void> _loadBackupCodes() async {
    try {
      final codes = await _twoFactorService.getBackupCodes();
      setState(() {
        _backupCodes = codes;
      });
    } catch (e) {
      _showErrorDialog(
        'Error',
        'No se pudieron cargar los códigos de respaldo',
      );
    }
  }

  Future<void> _enableTwoFactor() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final secret = await _twoFactorService.enableTwoFactor();
      final codes = await _twoFactorService.getBackupCodes();

      setState(() {
        _is2faEnabled = true;
        _secret = secret;
        _backupCodes = codes;
        _isLoading = false;
      });

      _showSecretAndBackupCodesDialog();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog('Error', e.toString());
    }
  }

  Future<void> _disableTwoFactor() async {
    final confirm = await _showConfirmationDialog(
      'Désactiver l\'authentification à deux facteurs',
      'Êtes-vous sûr de vouloir désactiver l\'authentification à deux facteurs? Cela réduira la sécurité de votre compte.',
    );

    if (confirm != true) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _twoFactorService.disableTwoFactor();

      setState(() {
        _is2faEnabled = false;
        _secret = null;
        _backupCodes = [];
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Authentification à deux facteurs désactivée'),
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog('Error', e.toString());
    }
  }

  Future<void> _regenerateBackupCodes() async {
    final confirm = await _showConfirmationDialog(
      'Régénérer les codes de secours',
      'Êtes-vous sûr de vouloir régénérer vos codes de secours? Les anciens codes ne fonctionneront plus.',
    );

    if (confirm != true) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final newCodes = await _twoFactorService.regenerateBackupCodes();

      setState(() {
        _backupCodes = newCodes;
        _isLoading = false;
      });

      _showBackupCodesDialog();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog('Error', e.toString());
    }
  }

  Future<void> _showSecretAndBackupCodesDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Configuration 2FA terminée'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Veuillez sauvegarder ces informations dans un endroit sûr. Vous en aurez besoin si vous perdez l\'accès à votre appareil:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Clave secreta
                const Text('Clé secrète:'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _secret ?? '',
                            style: const TextStyle(fontFamily: 'monospace'),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy),
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: _secret ?? ''),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Clé copiée dans le presse-papiers',
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Códigos de respaldo
                const Text(
                  'Codes de secours:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Utilisez ces codes si vous perdez accès à votre application d\'authentification. Chaque code ne peut être utilisé qu\'une seule fois.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 8),

                // Lista de códigos
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children:
                          _backupCodes
                              .map(
                                (code) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4.0,
                                  ),
                                  child: Text(
                                    code,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(
                    text:
                        'Secret: ${_secret}\n\nBackup codes:\n${_backupCodes.join('\n')}',
                  ),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Informations copiées dans le presse-papiers',
                    ),
                  ),
                );
              },
              child: const Text('Copier tout'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('J\'ai sauvegardé ces informations'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showBackupCodesDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nouveaux codes de secours'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Veuillez sauvegarder ces codes dans un endroit sûr. Chaque code ne peut être utilisé qu\'une seule fois.',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Lista de códigos
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children:
                          _backupCodes
                              .map(
                                (code) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4.0,
                                  ),
                                  child: Text(
                                    code,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: _backupCodes.join('\n')),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Codes copiés dans le presse-papiers'),
                  ),
                );
              },
              child: const Text('Copier les codes'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('J\'ai sauvegardé ces codes'),
            ),
          ],
        );
      },
    );
  }

  Future<bool?> _showConfirmationDialog(String title, String message) async {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Confirmer'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Authentification à deux facteurs')),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ícono y estado
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(
                              _is2faEnabled
                                  ? Icons.verified_user
                                  : Icons.security,
                              size: 48,
                              color:
                                  _is2faEnabled ? Colors.green : Colors.orange,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _is2faEnabled
                                        ? 'Authentification à deux facteurs activée'
                                        : 'Authentification à deux facteurs désactivée',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _is2faEnabled
                                        ? 'Votre compte est protégé par une couche de sécurité supplémentaire'
                                        : 'Activez l\'authentification à deux facteurs pour renforcer la sécurité de votre compte',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Explicación de 2FA
                    const Text(
                      'Qu\'est-ce que l\'authentification à deux facteurs?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'L\'authentification à deux facteurs (2FA) ajoute une couche de sécurité supplémentaire à votre compte. En plus de votre mot de passe, vous aurez besoin d\'un code temporaire généré par une application d\'authentification pour vous connecter.',
                      style: TextStyle(fontSize: 14),
                    ),

                    const SizedBox(height: 24),

                    // Botón de activación/desactivación
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            _is2faEnabled
                                ? _disableTwoFactor
                                : _enableTwoFactor,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _is2faEnabled
                                  ? Colors.red
                                  : Theme.of(context).primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          _is2faEnabled
                              ? 'Désactiver l\'authentification à deux facteurs'
                              : 'Activer l\'authentification à deux facteurs',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    if (_is2faEnabled) ...[
                      const SizedBox(height: 32),

                      // Sección de códigos de respaldo
                      const Text(
                        'Codes de secours',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Les codes de secours vous permettent de vous connecter à votre compte si vous n\'avez pas accès à votre application d\'authentification. Chaque code ne peut être utilisé qu\'une seule fois.',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 16),

                      // Botón para ver/regenerar códigos
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                _showBackupCodesDialog();
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              child: const Text('Voir les codes de secours'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _regenerateBackupCodes,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              child: const Text('Régénérer les codes'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
    );
  }
}
