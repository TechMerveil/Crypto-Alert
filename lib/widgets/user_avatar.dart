import 'dart:io';
import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final String displayName;
  final double size;
  final String? photoUrl;

  const UserAvatar({
    Key? key,
    required this.displayName,
    this.size = 40,
    this.photoUrl,
  }) : super(key: key);

  String _getInitials(String name) {
    if (name.isEmpty) return '?';

    final names = name.trim().split(' ');
    return names
        .map((name) => name.isNotEmpty ? name[0] : '')
        .take(2)
        .join()
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final initials = _getInitials(displayName);
    final colorIndex = displayName.hashCode % Colors.primaries.length;

    // Determinar si es una URL remota o una ruta de archivo local
    final bool hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;
    final bool isLocalFile =
        hasPhoto &&
        (photoUrl!.startsWith('/') || photoUrl!.startsWith('file://'));

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: Colors.primaries[colorIndex],
      child:
          hasPhoto
              ? null
              : Text(
                initials,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: size / 2.5,
                ),
              ),
      backgroundImage:
          hasPhoto
              ? isLocalFile
                  ? FileImage(File(photoUrl!)) as ImageProvider
                  : NetworkImage(photoUrl!)
              : null,
      onBackgroundImageError:
          hasPhoto
              ? (exception, stackTrace) {
                debugPrint('Error loading avatar image: $exception');
              }
              : null,
    );
  }
}
