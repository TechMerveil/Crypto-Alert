import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Politique de confidentialité')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Politique de confidentialité',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'Dernière mise à jour: 1 juin 2023',
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
            ),
            SizedBox(height: 24),
            _PolicySection(
              title: '1. Introduction',
              content:
                  'Bienvenue dans CryptoAlert. Notre priorité est la protection de vos données personnelles. Cette politique de confidentialité explique comment nous collectons, utilisons et protégeons vos informations personnelles lorsque vous utilisez notre application.',
            ),
            _PolicySection(
              title: '2. Informations que nous collectons',
              content:
                  'Nous collectons les informations suivantes:\n\n'
                  '• Informations de compte: votre email et mot de passe crypté lors de la création de votre compte.\n'
                  '• Préférences: vos paramètres et préférences dans l\'application.\n'
                  '• Données d\'utilisation: comment vous interagissez avec l\'application.\n'
                  '• Informations sur l\'appareil: type d\'appareil, système d\'exploitation, et identifiants uniques pour les notifications.',
            ),
            _PolicySection(
              title: '3. Comment nous utilisons vos informations',
              content:
                  'Nous utilisons vos informations pour:\n\n'
                  '• Fournir et améliorer nos services\n'
                  '• Personnaliser votre expérience\n'
                  '• Envoyer des notifications sur les prix des cryptomonnaies\n'
                  '• Assurer la sécurité de votre compte\n'
                  '• Analyser l\'utilisation de l\'application pour l\'améliorer',
            ),
            _PolicySection(
              title: '4. Sécurité des données',
              content:
                  'Nous prenons la sécurité de vos données très au sérieux. Nous utilisons des méthodes de cryptage avancées pour protéger vos informations sensibles comme les mots de passe et les préférences personnelles. Toutes les communications avec nos serveurs sont cryptées via SSL/TLS.',
            ),
            _PolicySection(
              title: '5. Partage de données',
              content:
                  'Nous ne vendons jamais vos données personnelles à des tiers. Nous pouvons partager certaines informations avec:\n\n'
                  '• Des fournisseurs de services qui nous aident à faire fonctionner l\'application\n'
                  '• Des autorités légales si nous y sommes contraints par la loi',
            ),
            _PolicySection(
              title: '6. Vos droits',
              content:
                  'Vous avez le droit de:\n\n'
                  '• Accéder à vos données personnelles\n'
                  '• Corriger ou mettre à jour vos informations\n'
                  '• Supprimer votre compte et vos données\n'
                  '• Désactiver les notifications\n'
                  '• Exporter vos données dans un format portable',
            ),
            _PolicySection(
              title: '7. Conformité RGPD',
              content:
                  'Notre application est conforme au Règlement Général sur la Protection des Données (RGPD) de l\'Union Européenne. Cela signifie que nous respectons des normes strictes concernant la collecte, l\'utilisation et la protection de vos données personnelles.',
            ),
            _PolicySection(
              title: '8. Modifications de la politique',
              content:
                  'Nous pouvons mettre à jour cette politique de confidentialité de temps en temps. Nous vous informerons de tout changement important par email ou par notification dans l\'application.',
            ),
            _PolicySection(
              title: '9. Nous contacter',
              content:
                  'Si vous avez des questions concernant cette politique de confidentialité ou vos données personnelles, veuillez nous contacter à privacy@cryptoalert.com',
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String content;

  const _PolicySection({Key? key, required this.title, required this.content})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }
}
