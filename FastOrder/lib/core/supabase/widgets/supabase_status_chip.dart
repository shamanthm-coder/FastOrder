import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/customer_theme.dart';
import '../supabase_connection_status.dart';
import '../supabase_service.dart';

/// Small backend status on the welcome screen (debug + configured builds).
class SupabaseStatusChip extends StatelessWidget {
  const SupabaseStatusChip({super.key});

  @override
  Widget build(BuildContext context) {
    final service = SupabaseService.instance;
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
              'Supabase · ${service.status.label}',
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

  (Color, IconData) _style(SupabaseConnectionStatus status) {
    return switch (status) {
      SupabaseConnectionStatus.connected => (
        CustomerTheme.green,
        Icons.cloud_done_rounded,
      ),
      SupabaseConnectionStatus.connectedWithWarnings => (
        CustomerTheme.orange,
        Icons.cloud_queue_rounded,
      ),
      SupabaseConnectionStatus.failed => (
        CustomerTheme.orange,
        Icons.cloud_off_rounded,
      ),
      SupabaseConnectionStatus.notConfigured => (
        CustomerTheme.muted,
        Icons.cloud_outlined,
      ),
    };
  }
}
