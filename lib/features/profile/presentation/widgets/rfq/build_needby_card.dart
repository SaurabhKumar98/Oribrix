import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/date_formatter.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_section_card.dart';

Widget buildNeedByCard(BuildContext context, RfqState state) {
  return buildSectionCard(
    context,
    isRequired: true,
    icon: Icons.calendar_month_outlined,
    title: 'When do you need it?',
    child: InkWell(
      onTap: () async {
        final now = DateTime.now();

        final selectedDate = await showDatePicker(
          context: context,
          initialDate: state.needBy ?? now,
          firstDate: now,
          lastDate: DateTime(now.year + 2, now.month, now.day),
        );

        if (selectedDate == null || !context.mounted) {
          return;
        }

        context.read<RfqBloc>().add(NeedByChanged(selectedDate));
      },
      borderRadius: BorderRadius.circular(context.radius(14)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(4),
          vertical: context.hp(1.8),
        ),
        decoration: BoxDecoration(
          color: context.appTheme.background,
          borderRadius: BorderRadius.circular(context.radius(14)),
          border: Border.all(color: context.appTheme.border),
        ),
        child: Row(
          children: [
            // Icon(
            //   Icons.calendar_today_outlined,
            //   size: context.sp(20),
            //   color: context.appTheme.primary,
            // ),

            // SizedBox(width: context.wp(3)),
            Expanded(
              child: Text(
                state.needBy == null
                    ? 'Select required date'
                    : DateFormatter.formatMonthName(
                        state.needBy!.toIso8601String(),
                      ),
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.w500,
                  color: state.needBy == null
                      ? context.appTheme.textSecondary
                      : context.appTheme.textPrimary,
                ),
              ),
            ),

            Icon(
              Icons.calendar_month_outlined,
              size: context.sp(20),
              color: context.appTheme.textSecondary,
            ),
          ],
        ),
      ),
    ),
  );
}
