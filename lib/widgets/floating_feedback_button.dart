import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/feedback_screen.dart';

class FloatingFeedbackButton extends StatelessWidget {
  final bool mini;
  final Color? backgroundColor;
  final Color? iconColor;

  const FloatingFeedbackButton({
    Key? key,
    this.mini = true,
    this.backgroundColor,
    this.iconColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return FloatingActionButton(
          mini: mini,
          backgroundColor:
              backgroundColor ?? Theme.of(context).colorScheme.secondary,
          onPressed: () {
            FeedbackScreen.showFeedbackDialog(
              context,
              userId: authProvider.user?.id,
            );
          },
          tooltip: 'Envoyer un feedback',
          child: Icon(
            Icons.feedback,
            color: iconColor ?? Theme.of(context).colorScheme.onSecondary,
          ),
        );
      },
    );
  }
}
