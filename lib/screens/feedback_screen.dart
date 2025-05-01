import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/feedback_form.dart';
import '../services/analytics_service.dart';
import '../constants/analytics_events.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(localizations.feedbackScreenTitle)),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          // Obtener el ID de usuario si está autenticado
          final String? userId = authProvider.user?.id;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Imagen decorativa
                Container(
                  width: double.infinity,
                  height: 120,
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Center(
                    child: Icon(
                      Icons.feedback,
                      size: 60,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),

                // Texto introductorio
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.feedbackHeading,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        localizations.feedbackDescription,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),

                      // Indicación de autenticación si el usuario no está autenticado
                      if (userId == null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            localizations.feedbackLoginTip,
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.primary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Formulario de feedback
                FeedbackForm(
                  userId: userId,
                  onSubmitSuccess: () {
                    // Registrar evento de feedback enviado
                    AnalyticsService().logEvent(
                      name: AnalyticsEvents.feedbackSubmitted,
                      parameters: {'source': 'feedback_screen'},
                    );

                    Navigator.of(context).pop();
                  },
                ),

                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  // Método estático para mostrar el formulario de feedback en un diálogo
  static Future<void> showFeedbackDialog(
    BuildContext context, {
    String? userId,
  }) async {
    final localizations = AppLocalizations.of(context)!;

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          content: SingleChildScrollView(
            child: FeedbackForm(
              userId: userId,
              onSubmitSuccess: () {
                // Registrar evento de feedback enviado
                AnalyticsService().logEvent(
                  name: AnalyticsEvents.feedbackSubmitted,
                  parameters: {'source': 'dialog'},
                );

                Navigator.of(context).pop();
              },
              onCancel: () => Navigator.of(context).pop(),
            ),
          ),
        );
      },
    );
  }
}
