import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A generic result card used in search results for both medicines and
/// procedures. Shows a title, subtitle, an optional severity chip, and an
/// icon appropriate to the content type.
class GuideCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? severity; // null for medicines
  final VoidCallback onTap;

  const GuideCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.severity,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
          foregroundColor: AppTheme.primaryBlue,
          child: Icon(icon),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: severity != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.severityColor(severity!).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  severity!.toUpperCase(),
                  style: TextStyle(
                    color: AppTheme.severityColor(severity!),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              )
            : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
