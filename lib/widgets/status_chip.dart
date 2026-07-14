import 'package:flutter/material.dart';

import '../models/report_model.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.status,
    this.compact = false,
  });

  final String status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: compact ? 13 : 15, color: style.foreground),
          const SizedBox(width: 5),
          Text(
            status,
            style: TextStyle(
              color: style.foreground,
              fontWeight: FontWeight.w700,
              fontSize: compact ? 11 : 12,
            ),
          ),
        ],
      ),
    );
  }

  _StatusStyle _styleFor(String value) {
    switch (value) {
      case ReportStatus.completed:
        return const _StatusStyle(
          background: Color(0xFFDCFCE7),
          foreground: Color(0xFF15803D),
          icon: Icons.check_circle_outline_rounded,
        );
      case ReportStatus.inProgress:
        return const _StatusStyle(
          background: Color(0xFFDBEAFE),
          foreground: Color(0xFF1D4ED8),
          icon: Icons.sync_rounded,
        );
      default:
        return const _StatusStyle(
          background: Color(0xFFFEF3C7),
          foreground: Color(0xFFB45309),
          icon: Icons.schedule_rounded,
        );
    }
  }
}

class _StatusStyle {
  const _StatusStyle({
    required this.background,
    required this.foreground,
    required this.icon,
  });

  final Color background;
  final Color foreground;
  final IconData icon;
}
