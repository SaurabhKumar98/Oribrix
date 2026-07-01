import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/setup_account/domain/models/site_model.dart';

class SiteCard extends StatelessWidget {
  final SiteModel site;
  final int index;

  final Function(String) onSiteChanged;
  final Function(String) onLocationChanged;
  final Function(String) onPincodeChanged;
  final VoidCallback onDelete;

  const SiteCard({
    super.key,
    required this.site,
    required this.index,
    required this.onSiteChanged,
    required this.onLocationChanged,
    required this.onPincodeChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.radius(24)),
        border: Border.all(color: const Color(0xFFE2E2E2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Site ${index + 1}',
                style: TextStyle(
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.w700,
                ),
              ),

              const Spacer(),

              if (index != 0)
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding: EdgeInsets.all(context.wp(2)),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFEFEF),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                      size: context.sp(18),
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: context.hp(2)),

          _field(
            context,
            hint: 'Site name',
            initialValue: site.siteName,
            onChanged: onSiteChanged,
          ),

          SizedBox(height: context.hp(1.5)),

          _field(
            context,
            hint: 'Location',
            initialValue: site.location,
            onChanged: onLocationChanged,
          ),

          SizedBox(height: context.hp(1.5)),

          _field(
            context,
            hint: 'Pincode',
            initialValue: site.pincode,
            keyboardType: TextInputType.number,
            onChanged: onPincodeChanged,
          ),
        ],
      ),
    );
  }

  Widget _field(
    BuildContext context, {
    required String hint,
    required Function(String) onChanged,
    required String initialValue,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: context.hp(6.5),
      padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(context.radius(18)),
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: Center(
        child: TextFormField(
          initialValue: initialValue,
          keyboardType: keyboardType,
          cursorColor: AppColors.primary,
          decoration: InputDecoration(
            hintText: hint,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            isCollapsed: true,
            contentPadding: EdgeInsets.zero,
            hintStyle: TextStyle(
              color: const Color(0xFFA0A0A0),
              fontSize: context.sp(14),
            ),
          ),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
