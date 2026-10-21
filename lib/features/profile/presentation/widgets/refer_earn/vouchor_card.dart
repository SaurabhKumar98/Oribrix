import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/date_formatter.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/referral_response_model.dart';

class _StatusStyle {
  final Color color;
  final String label;
  final IconData icon;
  const _StatusStyle(this.color, this.label, this.icon);
}

_StatusStyle _styleFor(VoucherStatus s) {
  switch (s) {
    case VoucherStatus.active:
      return const _StatusStyle(Color(0xFF16A34A), 'ACTIVE', Icons.check_circle);
    case VoucherStatus.used:
      return const _StatusStyle(Color(0xFF6B7280), 'USED', Icons.task_alt);
    case VoucherStatus.expired:
      return const _StatusStyle(Color(0xFFDC2626), 'EXPIRED', Icons.timer_off);
    case VoucherStatus.unknown:
      return const _StatusStyle(Color(0xFF9CA3AF), 'UNKNOWN', Icons.help_outline);
  }
}

class VoucherCard extends StatelessWidget {
  final ReferralVoucher voucher;
  const VoucherCard({super.key, required this.voucher});

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(voucher.status);
    final isActive = voucher.status == VoucherStatus.active;
    final leftWidth = context.wp(28);
    final accent = isActive ? style.color : Colors.grey;

    return Opacity(
      opacity: isActive ? 1 : 0.75,
      child: ClipPath(
        clipper: _TicketClipper(
          notchX: leftWidth,
          notchRadius: 10,
          cornerRadius: context.radius(20),
        ),
        child: Container(
          color: context.appTheme.white,
          child: IntrinsicHeight(
            
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch, 
              children: [
                // LEFT: amount
                Container(
                  width: leftWidth,
                  color: accent.withOpacity(0.12),
                  padding: EdgeInsets.symmetric(horizontal: context.wp(2)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        voucher.discountType.toLowerCase() == 'percent'
                            ? '${voucher.amount}%'
                            : '₹${voucher.amount}',
                        style: TextStyle(
                          fontSize: context.sp(24),
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                      SizedBox(height: context.hp(0.3)),
                      Text(
                        'OFF',
                        style: TextStyle(
                          fontSize: context.sp(11),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),

                // dashed divider
                const _DashedVerticalLine(),

                // RIGHT: details
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.wp(3.5),
                      context.hp(1.6),
                      context.wp(3.5),
                      context.hp(1.6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                voucher.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: context.sp(13),
                                  fontWeight: FontWeight.w700,
                                  color: context.appTheme.black,
                                ),
                              ),
                            ),
                            SizedBox(width: context.wp(2)),
                            _StatusChip(style: style),
                          ],
                        ),
                        SizedBox(height: context.hp(0.8)),
                        Text(
                          'Min order ₹${voucher.minOrderValue}',
                          style: TextStyle(
                            fontSize: context.sp(11.5),
                            color: Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: context.hp(0.3)),
                        Text(
                          _dateLine(voucher),
                          style: TextStyle(
                            fontSize: context.sp(11.5),
                            color: voucher.status == VoucherStatus.expired
                                ? const Color(0xFFDC2626)
                                : Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: context.hp(1.2)),
                        _CodeBox(code: voucher.uniqueId, enabled: isActive),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _dateLine(ReferralVoucher v) {
    switch (v.status) {
      case VoucherStatus.used:
        return 'Used on ${formatDate(v.usedAt)}';
      case VoucherStatus.expired:
        return 'Expired on ${formatDate(v.expiryDate)}';
      default:
        final days = v.expiryDate?.difference(DateTime.now()).inDays;
        final left = (days != null && days >= 0) ? ' • $days days left' : '';
        return 'Valid till ${formatDate(v.expiryDate)}$left';
    }
  }
}

class _StatusChip extends StatelessWidget {
  final _StatusStyle style;
  const _StatusChip({required this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(2),
        vertical: context.hp(0.35),
      ),
      decoration: BoxDecoration(
        color: style.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: context.sp(11), color: style.color),
          const SizedBox(width: 3),
          Text(
            style.label,
            style: TextStyle(
              fontSize: context.sp(9.5),
              fontWeight: FontWeight.w800,
              color: style.color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  final String code;
  final bool enabled;
  const _CodeBox({required this.code, required this.enabled});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: !enabled
          ? null
          : () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Voucher code $code copied')),
              );
            },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(2.5),
          vertical: context.hp(0.6),
        ),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.appTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              code,
              style: TextStyle(
                fontSize: context.sp(12),
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: context.appTheme.black,
              ),
            ),
            if (enabled) ...[
              SizedBox(width: context.wp(2)),
              Icon(Icons.copy_rounded,
                  size: context.sp(14), color: Colors.grey.shade600),
            ],
          ],
        ),
      ),
    );
  }
}

class _DashedVerticalLine extends StatelessWidget {
  const _DashedVerticalLine();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 1,
      child: CustomPaint(painter: _DashPainter(Colors.grey.shade300)),
    );
  }
}

class _DashPainter extends CustomPainter {
  final Color color;
  _DashPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    double y = 12;
    while (y < size.height - 12) {
      canvas.drawLine(Offset(0, y), Offset(0, y + 5), paint);
      y += 9;
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.color != color;
}

class _TicketClipper extends CustomClipper<Path> {
  final double notchX;
  final double notchRadius;
  final double cornerRadius;

  _TicketClipper({
    required this.notchX,
    required this.notchRadius,
    required this.cornerRadius,
  });

  @override
  Path getClip(Size size) {
    final card = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(cornerRadius),
      ));
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(notchX, 0), radius: notchRadius))
      ..addOval(Rect.fromCircle(
          center: Offset(notchX, size.height), radius: notchRadius));
    return Path.combine(PathOperation.difference, card, notches);
  }

  @override
  bool shouldReclip(covariant _TicketClipper old) =>
      old.notchX != notchX ||
      old.notchRadius != notchRadius ||
      old.cornerRadius != cornerRadius;
}