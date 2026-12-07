import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';

class RfqSubmitButton extends StatelessWidget {
  const RfqSubmitButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RfqBloc, RfqState>(
      buildWhen: (previous, current) {
        return previous.addedItems != current.addedItems ||
            previous.loading != current.loading ||
            previous.hasOpenQuotation != current.hasOpenQuotation;
      },
      builder: (context, state) {
        return SafeArea(
          child: Container(
            padding: EdgeInsets.fromLTRB(
              context.wp(5),
              context.hp(1.2),
              context.wp(5),
              context.hp(1.2),
            ),
            decoration: BoxDecoration(
              color: context.appTheme.background,
              border: Border(top: BorderSide(color: context.appTheme.border)),
            ),
            child: SizedBox(
              height: context.hp(6.5),
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    state.addedItems.isEmpty ||
                        state.loading ||
                        state.hasOpenQuotation
                    ? null
                    : () {
                        context.read<RfqBloc>().add(const SubmitRfqPressed());
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.appTheme.primary,
                  foregroundColor: context.appTheme.white,
                  disabledBackgroundColor: context.appTheme.border,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.radius(40)),
                  ),
                ),
                child: state.loading
                    ? SizedBox(
                        height: context.wp(5),
                        width: context.wp(5),
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        'Submit RFQ',
                        style: TextStyle(
                          fontSize: context.sp(16),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
