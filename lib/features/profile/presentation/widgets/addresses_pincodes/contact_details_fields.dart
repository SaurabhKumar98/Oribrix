import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

/// Name and phone fields styled like Flipkart Minutes and Amazon checkout.
class ContactDetailsFields extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController mobileController;
  final TextEditingController alternateController;
  final String nameError;
  final String mobileError;
  final String alternateError;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onMobileChanged;
  final ValueChanged<String> onAlternateChanged;

  const ContactDetailsFields({
    super.key,
    required this.nameController,
    required this.mobileController,
    required this.alternateController,
    required this.nameError,
    required this.mobileError,
    required this.alternateError,
    required this.onNameChanged,
    required this.onMobileChanged,
    required this.onAlternateChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _labeledField(
          context,
          label: 'Full name',
          requiredField: true,
          errorText: nameError,
          child: _boxedField(
            context,
            controller: nameController,
            hint: 'Name of the person receiving the order',
            errorText: nameError,
            textCapitalization: TextCapitalization.words,
            prefix: Icon(
              Icons.person_outline_rounded,
              size: context.sp(18),
              color: theme.textSecondary,
            ),
            onChanged: onNameChanged,
          ),
        ),
        SizedBox(height: context.hp(1.5)),
        _labeledField(
          context,
          label: 'Mobile number',
          requiredField: true,
          errorText: mobileError,
          child: _boxedField(
            context,
            controller: mobileController,
            hint: '10-digit mobile number',
            errorText: mobileError,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            prefix: _countryCode(context),
            onChanged: onMobileChanged,
          ),
        ),
        SizedBox(height: context.hp(0.6)),
        Text(
          'Delivery updates are sent to this number',
          style: TextStyle(
            fontSize: context.sp(11),
            fontWeight: FontWeight.w500,
            color: theme.textSecondary,
          ),
        ),
        SizedBox(height: context.hp(1.5)),
        _labeledField(
          context,
          label: 'Alternate mobile',
          requiredField: false,
          errorText: alternateError,
          child: _boxedField(
            context,
            controller: alternateController,
            hint: 'Optional',
            errorText: alternateError,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            prefix: _countryCode(context),
            onChanged: onAlternateChanged,
          ),
        ),
      ],
    );
  }
}

Widget _countryCode(BuildContext context) {
  return Text(
    '+91',
    style: TextStyle(
      fontSize: context.sp(14),
      fontWeight: FontWeight.w800,
      color: context.appTheme.textPrimary,
    ),
  );
}

Widget _labeledField(
  BuildContext context, {
  required String label,
  required bool requiredField,
  required String errorText,
  required Widget child,
}) {
  final theme = context.appTheme;
  final hasError = errorText.trim().isNotEmpty;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: context.sp(13),
              fontWeight: FontWeight.w700,
              color: theme.textPrimary,
            ),
          ),
          if (requiredField)
            Padding(
              padding: EdgeInsets.only(left: context.wp(0.8)),
              child: Text(
                '*',
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w700,
                  color: theme.error,
                ),
              ),
            ),
        ],
      ),
      SizedBox(height: context.hp(0.8)),
      child,
      if (hasError) ...[
        SizedBox(height: context.hp(0.55)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: context.sp(13),
              color: theme.error,
            ),
            SizedBox(width: context.wp(1.2)),
            Expanded(
              child: Text(
                errorText,
                style: TextStyle(
                  fontSize: context.sp(11),
                  fontWeight: FontWeight.w500,
                  color: theme.error,
                ),
              ),
            ),
          ],
        ),
      ],
    ],
  );
}

Widget _boxedField(
  BuildContext context, {
  required TextEditingController controller,
  required String hint,
  required String errorText,
  required Widget prefix,
  required ValueChanged<String> onChanged,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
  TextCapitalization textCapitalization = TextCapitalization.none,
}) {
  final theme = context.appTheme;
  final hasError = errorText.trim().isNotEmpty;
  final borderColor = hasError ? theme.error : theme.border;

  return Container(
    decoration: BoxDecoration(
      color: theme.background,
      borderRadius: BorderRadius.circular(context.radius(14)),
      border: Border.all(color: borderColor, width: hasError ? 1.2 : 1),
    ),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: context.wp(3)),
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: borderColor)),
            ),
            child: prefix,
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              textCapitalization: textCapitalization,
              onChanged: onChanged,
              cursorColor: theme.navy,
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w500,
                  color: theme.textSecondary.withValues(alpha: 0.8),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: context.wp(3),
                  vertical: context.hp(1.6),
                ),
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
