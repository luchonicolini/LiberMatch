import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

/// Celebratory but restrained mark used after an email is sent.
///
/// [size] scales the whole composition so the same mark can be reused on a
/// success page and inside a confirmation sheet.
class EmailSentMark extends StatelessWidget {
  const EmailSentMark({this.size = 88, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final inner = size * 0.72;
    final badge = size * 0.3;

    return Semantics(
      excludeSemantics: true,
      child: Center(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lavender.withValues(alpha: 0.5),
                ),
              ),
              Container(
                width: inner,
                height: inner,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.deepViolet,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepViolet.withValues(alpha: 0.2),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.mark_email_read_outlined,
                  size: size * 0.34,
                  color: AppColors.white,
                ),
              ),
              Positioned(
                right: size * 0.045,
                bottom: size * 0.045,
                child: Container(
                  width: badge,
                  height: badge,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.white,
                    border: Border.all(color: AppColors.warmPaper, width: 3),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: badge * 0.62,
                    color: AppColors.deepViolet,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
