// lib/widgets/badge_chip.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user_profile.dart';
import '../utils/app_theme.dart';

class BadgeChip extends StatelessWidget {
  final UserBadge badge;

  const BadgeChip({super.key, required this.badge});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message:
          '${badge.description}\nEarned: ${DateFormat('dd MMM yyyy').format(badge.earnedAt)}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.bgGreen,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderGreen),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(badge.icon, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              badge.name,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}