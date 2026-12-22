import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_response_model.dart';

Widget addressCard(
  BuildContext context,
  AddressModel address, {
  required VoidCallback onDefaultTap,
  VoidCallback? onEdit,
  VoidCallback? onDelete,
}) {
  final theme = context.appTheme;
  final isDefault = address.isSelect;

  // ---- type styling ---------------------------------------------------------
  final type = address.addressType.toLowerCase();
  final IconData typeIcon;
  final Color typeColor;

  if (type == "home") {
    typeIcon = Icons.home_rounded;
    typeColor = theme.navy;
  } else if (type == "work") {
    typeIcon = Icons.work_rounded;
    typeColor = Colors.blue.shade700;
  } else {
    typeIcon = Icons.location_on_rounded;
    typeColor = Colors.orange.shade700;
  }

  // ---- safe text building ---------------------------------------------------
  final String? siteNameRaw = address.siteName;
  final String? mobileRaw = address.mobileNo;
  final String? landmarkRaw = address.landmark;

  final title = (siteNameRaw ?? '').trim().isNotEmpty
      ? siteNameRaw!.trim()
      : address.addressType;

  final line1 = <String?>[
    address.address,
    landmarkRaw,
  ].where((e) => e != null && e.trim().isNotEmpty).join(', ');

  final line2 = <String?>[
    address.city,
    address.state,
  ].where((e) => e != null && e.trim().isNotEmpty).join(', ');

  final fullAddress = [
    line1,
    if (line2.isNotEmpty)
      "$line2 - ${address.pinCode}"
    else
      "${address.pinCode}",
  ].where((e) => e.isNotEmpty).join('\n');

  final hasMobile = (mobileRaw ?? '').trim().isNotEmpty;
  final recipientName = address.fullName.trim();
  final needsContact = !address.recipientDetailsComplete;

  return Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: theme.white,
      borderRadius: BorderRadius.circular(context.radius(18)),
      border: Border.all(
        color: isDefault ? theme.navy : theme.border,
        width: isDefault ? 1.4 : 0.8,
      ),
      boxShadow: [
        BoxShadow(
          color: theme.black.withValues(alpha: 0.05),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ------------------------------------------------------------------
        // Header: icon, title, type chip, default badge
        // ------------------------------------------------------------------
        Padding(
          padding: EdgeInsets.fromLTRB(
            context.wp(4),
            context.hp(1.8),
            context.wp(4),
            0,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: context.wp(11.5),
                height: context.wp(11.5),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(context.radius(14)),
                ),
                child: Icon(typeIcon, color: typeColor, size: context.sp(22)),
              ),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.w800,
                        color: theme.textPrimary,
                      ),
                    ),
                    SizedBox(height: context.hp(0.4)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(2.2),
                        vertical: context.hp(0.2),
                      ),
                      decoration: BoxDecoration(
                        color: typeColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        address.addressType,
                        style: TextStyle(
                          fontSize: context.sp(10.5),
                          fontWeight: FontWeight.w700,
                          color: typeColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isDefault)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(2.8),
                    vertical: context.hp(0.5),
                  ),
                  decoration: BoxDecoration(
                    color: theme.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(context.radius(20)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: context.sp(13),
                        color: theme.success,
                      ),
                      SizedBox(width: context.wp(1)),
                      Text(
                        "Default",
                        style: TextStyle(
                          fontSize: context.sp(11),
                          fontWeight: FontWeight.w800,
                          color: theme.success,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // ------------------------------------------------------------------
        // Address + phone
        // ------------------------------------------------------------------
        Padding(
          padding: EdgeInsets.fromLTRB(
            context.wp(4),
            context.hp(1.5),
            context.wp(4),
            context.hp(1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (recipientName.isNotEmpty)
                Text(
                  recipientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(13.5),
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
              if (hasMobile) ...[
                SizedBox(height: context.hp(0.25)),
                Text(
                  '+91 ${mobileRaw!.trim()}',
                  style: TextStyle(
                    fontSize: context.sp(12.5),
                    fontWeight: FontWeight.w600,
                    color: theme.textSecondary,
                  ),
                ),
              ],
              if (recipientName.isNotEmpty || hasMobile)
                SizedBox(height: context.hp(0.8)),
              Text(
                fullAddress,
                style: TextStyle(
                  fontSize: context.sp(13),
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                  color: theme.textSecondary,
                ),
              ),
              if (needsContact) ...[
                SizedBox(height: context.hp(1)),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(2.8),
                    vertical: context.hp(0.8),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(context.radius(10)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: context.sp(15),
                        color: Colors.orange.shade800,
                      ),
                      SizedBox(width: context.wp(1.8)),
                      Expanded(
                        child: Text(
                          'Add name and phone for delivery',
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.w700,
                            color: Colors.orange.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        // ------------------------------------------------------------------
        // Actions (tinted footer)
        // ------------------------------------------------------------------
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: theme.background,
            border: Border(top: BorderSide(color: theme.border, width: 0.8)),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(2),
            vertical: context.hp(0.4),
          ),
          child: Row(
            children: [
              if (!isDefault)
                _ActionButton(
                  icon: Icons.radio_button_unchecked_rounded,
                  label: "Set as default",
                  color: theme.navy,
                  onTap: onDefaultTap,
                )
              else
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(2),
                    vertical: context.hp(1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_shipping_outlined,
                        size: context.sp(15),
                        color: theme.textSecondary,
                      ),
                      SizedBox(width: context.wp(1.6)),
                      Text(
                        "Delivering here by default",
                        style: TextStyle(
                          fontSize: context.sp(11.5),
                          fontWeight: FontWeight.w600,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              _ActionButton(
                icon: Icons.edit_outlined,
                label: "Edit",
                color: theme.navy,
                onTap: onEdit,
              ),
              if (!isDefault)
                _ActionButton(
                  icon: Icons.delete_outline_rounded,
                  label: "Delete",
                  color: theme.error,
                  onTap: onDelete,
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(2.5),
          vertical: context.hp(1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: context.sp(17), color: color),
            SizedBox(width: context.wp(1.2)),
            Text(
              label,
              style: TextStyle(
                fontSize: context.sp(12.5),
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
