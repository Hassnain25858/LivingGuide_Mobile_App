import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

// ══════════════ PAGE HEADER WITH BACK BUTTON ══════════════
class EcoPageHeader extends StatelessWidget {
  final String title;
  final List<Widget>? actions;

  const EcoPageHeader({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        left: 20,
        right: 20,
        bottom: 16,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.green7,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Center(
                child: Text('‹', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.t2)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.t1,
              ),
            ),
          ),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}

// ══════════════ SECTION HEADER ══════════════
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double? topPadding;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.topPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, topPadding ?? 16, 20, 9),
      child: Row(
        children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.t1)),
          const Spacer(),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Text(actionLabel!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.green)),
            ),
        ],
      ),
    );
  }
}

// ══════════════ ECO CHIP ══════════════
class EcoChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const EcoChip({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.green : AppColors.white,
          border: Border.all(color: selected ? AppColors.green : AppColors.border, width: 1.5),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.t3),
        ),
      ),
    );
  }
}

// ══════════════ GREEN BUTTON ══════════════
class GreenButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool outline;

  const GreenButton({super.key, required this.label, required this.onTap, this.outline = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: outline ? null : const LinearGradient(colors: [AppColors.green, AppColors.green2]),
          border: outline ? Border.all(color: AppColors.green, width: 1.5) : null,
          color: outline ? Colors.transparent : null,
          borderRadius: BorderRadius.circular(13),
          boxShadow: outline ? null : [
            BoxShadow(color: AppColors.green.withOpacity(0.32), blurRadius: 20, offset: const Offset(0, 6)),
          ],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: outline ? AppColors.green : Colors.white),
        ),
      ),
    );
  }
}

// ══════════════ ECO CARD ══════════════
class EcoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final BorderRadius? borderRadius;

  const EcoCard({super.key, required this.child, this.padding, this.borderRadius});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: borderRadius ?? BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.green.withOpacity(0.10), blurRadius: 12, offset: const Offset(0, 2))],
      ),
      child: child,
    );
  }
}

// ══════════════ TAG BADGE ══════════════
class EcoTag extends StatelessWidget {
  final String label;
  final Color? bg;
  final Color? fg;

  const EcoTag({super.key, required this.label, this.bg, this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg ?? AppColors.green6,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg ?? AppColors.green)),
    );
  }
}

// ══════════════ PROGRESS ROW ══════════════
class EcoProgressRow extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final String valueLabel;

  const EcoProgressRow({super.key, required this.label, required this.value, required this.color, required this.valueLabel});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.t2)),
            Text(valueLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 5,
            backgroundColor: AppColors.green6,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}