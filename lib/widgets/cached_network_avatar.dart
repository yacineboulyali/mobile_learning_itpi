import 'package:flutter/material.dart';

/// Widget pour afficher un avatar avec gestion du cache
/// Force le rafraîchissement de l'image en ajoutant un timestamp
class CachedNetworkAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final String? fallbackText;
  final Color? backgroundColor;

  const CachedNetworkAvatar({
    super.key,
    this.imageUrl,
    required this.radius,
    this.fallbackText,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      // Remove existing query parameters and add fresh timestamp
      final baseUrl = imageUrl!.split('?').first;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      imageProvider = NetworkImage('$baseUrl?t=$timestamp');
    }

    return CircleAvatar(
      radius: radius,
      // ignore: deprecated_member_use
      backgroundColor:
          backgroundColor ??
          Theme.of(context).primaryColor.withValues(alpha: 0.1),
      backgroundImage: imageProvider,
      child: imageProvider == null
          ? Text(
              _getInitials(fallbackText),
              style: TextStyle(
                fontSize: radius * 0.5,
                fontWeight: FontWeight.bold,
                color: backgroundColor != null
                    ? _getContrastColor(backgroundColor!)
                    : Theme.of(context).primaryColor,
              ),
            )
          : null,
    );
  }

  /// Obtient les initiales du texte (première lettre)
  String _getInitials(String? text) {
    if (text == null || text.isEmpty) return '?';
    return text.trim().substring(0, 1).toUpperCase();
  }

  /// Calcule une couleur contrastée pour le texte
  Color _getContrastColor(Color backgroundColor) {
    // Calcul de la luminance
    final luminance = backgroundColor.computeLuminance();
    // Si la couleur est sombre, retourner blanc, sinon noir
    return luminance > 0.5 ? Colors.black87 : Colors.white;
  }
}
