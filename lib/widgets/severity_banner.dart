import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/procedure_step.dart';
import '../theme/app_theme.dart';

/// A prominent banner shown at the top of a procedure/emergency view.
/// Displays a red "Call 108" button for critical severity procedures.
class SeverityBanner extends StatelessWidget {
  final ProcedureSeverity severity;
  final bool professionalHelpRequired;

  const SeverityBanner({
    super.key,
    required this.severity,
    this.professionalHelpRequired = true,
  });

  Future<void> _callEmergency() async {
    final uri = Uri(scheme: 'tel', path: '108');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCritical = severity == ProcedureSeverity.critical;
    final color = AppTheme.severityColor(severity.name);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(isCritical ? 1.0 : 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            isCritical ? Icons.emergency_rounded : Icons.info_outline_rounded,
            color: isCritical ? Colors.white : color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isCritical
                  ? 'banner_critical'.tr()
                  : professionalHelpRequired
                      ? 'banner_seek_help'.tr()
                      : 'banner_low_risk'.tr(),
              style: TextStyle(
                color: isCritical ? Colors.white : color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (isCritical)
            ElevatedButton.icon(
              onPressed: _callEmergency,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.emergencyRed,
                minimumSize: const Size(0, 44),
              ),
              icon: const Icon(Icons.call),
              label: const Text('108'),
            ),
        ],
      ),
    );
  }
}
