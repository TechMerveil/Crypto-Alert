import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/feedback_service.dart';
import '../providers/feedback_provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class FeedbackForm extends StatefulWidget {
  final String? userId;
  final Function()? onSubmitSuccess;
  final Function()? onCancel;

  const FeedbackForm({
    Key? key,
    this.userId,
    this.onSubmitSuccess,
    this.onCancel,
  }) : super(key: key);

  @override
  State<FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends State<FeedbackForm> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  final _emailController = TextEditingController();

  FeedbackCategory _selectedCategory = FeedbackCategory.generalFeedback;
  bool _isLocalLoading = false;
  String? _localErrorMessage;

  @override
  void dispose() {
    _messageController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Consumer<FeedbackProvider>(
      builder: (context, feedbackProvider, _) {
        // Usar isLoading del provider o el estado local
        final isSubmitting = feedbackProvider.isLoading || _isLocalLoading;

        // Priorizar el mensaje de error local
        final errorMessage =
            _localErrorMessage ??
            (feedbackProvider.errorMessage.isNotEmpty
                ? feedbackProvider.errorMessage
                : null);

        return Card(
          margin: const EdgeInsets.all(16.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    localizations.feedbackFormTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Selector de categoría
                  DropdownButtonFormField<FeedbackCategory>(
                    decoration: InputDecoration(
                      labelText: localizations.categoryLabel,
                      border: const OutlineInputBorder(),
                    ),
                    value: _selectedCategory,
                    items:
                        feedbackProvider.availableCategories.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(
                              _getCategoryName(category, localizations),
                            ),
                          );
                        }).toList(),
                    onChanged:
                        isSubmitting
                            ? null
                            : (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedCategory = value;
                                });
                              }
                            },
                  ),
                  const SizedBox(height: 16),

                  // Mensaje de feedback
                  TextFormField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      labelText: localizations.messageLabel,
                      hintText: localizations.messageHint,
                      border: const OutlineInputBorder(),
                    ),
                    maxLines: 5,
                    enabled: !isSubmitting,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return localizations.messageRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Email (opcional)
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: localizations.emailLabel,
                      hintText: localizations.emailHint,
                      border: const OutlineInputBorder(),
                    ),
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        // Validación simple de email
                        final emailRegex = RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        );
                        if (!emailRegex.hasMatch(value)) {
                          return localizations.emailInvalid;
                        }
                      }
                      return null;
                    },
                  ),

                  // Mensaje de error
                  if (errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        errorMessage,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Botones
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed:
                            isSubmitting
                                ? null
                                : widget.onCancel ??
                                    () => Navigator.of(context).pop(),
                        child: Text(localizations.cancelButton),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed:
                            isSubmitting
                                ? null
                                : () => _submitFeedback(feedbackProvider),
                        child:
                            isSubmitting
                                ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                : Text(localizations.sendButton),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getCategoryName(
    FeedbackCategory category,
    AppLocalizations localizations,
  ) {
    switch (category) {
      case FeedbackCategory.generalFeedback:
        return localizations.generalFeedback;
      case FeedbackCategory.bugReport:
        return localizations.bugReport;
      case FeedbackCategory.featureRequest:
        return localizations.featureRequest;
      case FeedbackCategory.performanceIssue:
        return localizations.performanceIssue;
      case FeedbackCategory.other:
        return localizations.otherFeedback;
    }
  }

  Future<void> _submitFeedback(FeedbackProvider provider) async {
    final localizations = AppLocalizations.of(context)!;
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    setState(() {
      _isLocalLoading = true;
      _localErrorMessage = null;
    });

    try {
      final message = _messageController.text.trim();
      final email =
          _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim();

      bool success;

      if (widget.userId != null) {
        success = await provider.submitFeedback(
          userId: widget.userId!,
          message: message,
          category: _selectedCategory,
          email: email,
        );
      } else {
        success = await provider.submitAnonymousFeedback(
          message: message,
          category: _selectedCategory,
          email: email,
        );
      }

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.feedbackSuccess),
            backgroundColor: Colors.green,
          ),
        );

        if (widget.onSubmitSuccess != null) {
          widget.onSubmitSuccess!();
        }
      } else {
        setState(() {
          _localErrorMessage = localizations.feedbackError;
        });
      }
    } catch (e) {
      setState(() {
        _localErrorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLocalLoading = false;
        });
      }
    }
  }
}
