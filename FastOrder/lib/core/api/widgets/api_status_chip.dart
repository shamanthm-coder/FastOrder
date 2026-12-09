import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../api_connection_status.dart';
import '../api_service.dart';

/// Small AWS backend status chip on the welcome screen.
class ApiStatusChip extends StatelessWidget {
  const ApiStatusChip({super.key});

  @override
  Widget build(BuildContext context) {
    final service = ApiService.instance;
    final (color, icon) = _style(service.status);

    return Tooltip(
      message: service.message,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              'AWS · ${service.status.label}',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  (Color, IconData) _style(ApiConnectionStatus status) {
    return switch (status) {
      ApiConnectionStatus.connected => (
          const Color(0xFF2ECC71),
          Icons.cloud_done_rounded,
        ),
      ApiConnectionStatus.connectedWithWarnings => (
          const Color(0xFFF39C12),
          Icons.cloud_queue_rounded,
        ),
      ApiConnectionStatus.failed => (
          const Color(0xFFE74C3C),
          Icons.cloud_off_rounded,
        ),
      ApiConnectionStatus.notConfigured => (
          Colors.grey,
          Icons.cloud_outlined,
        ),
    };
  }
}
