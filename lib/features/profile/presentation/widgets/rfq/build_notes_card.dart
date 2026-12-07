import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_section_card.dart';

Widget buildNotesCard(
  BuildContext context, {
  required TextEditingController controller,
}) {
  return buildSectionCard(
    context,
    icon: Icons.notes_outlined,
    title: 'Requested Price & Reason',
    child: TextField(
      controller: controller,
      minLines: 2,
      maxLines: 4,
      textCapitalization: TextCapitalization.sentences,
      onChanged: (value) {
        context.read<RfqBloc>().add(NotesChanged(value));
      },
      style: TextStyle(
        fontSize: context.sp(14),
        fontWeight: FontWeight.w500,
        color: context.appTheme.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Requesting ₹320/unit because ordering 100 bags',
        
        hintStyle: TextStyle(
          fontSize: context.sp(13),
          color: context.appTheme.textSecondary,
        ),
        filled: true,
        fillColor: context.appTheme.background,
        contentPadding: EdgeInsets.symmetric(
          horizontal: context.wp(4),
          vertical: context.hp(1.6),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(context.radius(14)),
          borderSide: BorderSide(color: context.appTheme.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(context.radius(14)),
          borderSide: BorderSide(color: context.appTheme.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(context.radius(14)),
          borderSide: BorderSide(color: context.appTheme.primary),
        ),
      ),
    ),
  );
}
