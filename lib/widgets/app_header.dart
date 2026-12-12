import 'package:dipsatch/constant/colors.dart';
import 'package:flutter/material.dart';


class AppHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool showBackButton;
  final VoidCallback? onBack;
  final EdgeInsetsGeometry? padding;

  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBackButton = true,
    this.onBack,
    this.padding,
  });

  void _handleBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSubtitle = subtitle != null && subtitle!.trim().isNotEmpty;

    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (showBackButton) ...[
                _HeaderBackButton(onTap: () => _handleBack(context)),
                const SizedBox(width: 12),
              ],
              Flexible(
                child: Image.asset(
                  'images/logo.png',
                  height: 36,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerLeft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            title,
            style: TextStyle(
              color: headingColor.value,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              fontSize: 24,
              height: 1.2,
            ),
          ),
          if (hasSubtitle) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: TextStyle(
                color: labelColor.value,
                fontWeight: FontWeight.w400,
                fontSize: 15,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _HeaderBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Ink(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: dividerColor.value,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Icons.chevron_left_rounded,
                size: 22,
                color: primaryColor.value,
              ),
            ),
          ),
        ),
      ),
    );
  }
}