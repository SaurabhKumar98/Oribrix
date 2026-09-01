import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/models/policies/legal_policy_type.dart';
import 'package:housizy/features/profile/domain/repository/policies/legal_and_policies_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/policies/legal_and_policies_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/policies/legal_and_policies_event.dart';
import 'package:housizy/features/profile/presentation/bloc/policies/legal_and_policies_state.dart';

class CancellationPolicyScreen extends StatelessWidget {
  const CancellationPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LegalAndPoliciesBloc(sl<LegalAndPoliciesRepository>())
        ..add(const FetchLegalAndPolicies(type: LegalPolicyType.cancellation)),
      child: const _CancellationPolicyView(),
    );
  }
}

class _CancellationPolicyView extends StatelessWidget {
  const _CancellationPolicyView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LegalAndPoliciesBloc, LegalAndPoliciesState>(
      builder: (context, state) {
        if (state.isLoading && state.policyData == null) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: const AppAppBar(title: 'Cancellation Policy'),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (state.errorMessage != null && state.policyData == null) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: const AppAppBar(title: 'Cancellation Policy'),
            body: _CancellationPolicyError(message: state.errorMessage ?? ''),
          );
        }

        final data = state.policyData;

        if (data == null) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: const AppAppBar(title: 'Cancellation Policy'),
            body: const Center(
              child: Text('Cancellation Policy not available'),
            ),
          );
        }

        return Scaffold(
          backgroundColor: context.appTheme.background,

          appBar: AppAppBar(
            title: data.title.isEmpty ? 'Cancellation Policy' : data.title,
          ),

          body: SafeArea(
            top: false,
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<LegalAndPoliciesBloc>().add(
                  const FetchLegalAndPolicies(
                    type: LegalPolicyType.cancellation,
                  ),
                );
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(context.wp(4)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CancellationPolicyTitle(
                      title: data.title.isEmpty
                          ? 'Cancellation Policy'
                          : data.title,
                      lastUpdated: data.lastUpdated,
                    ),

                    SizedBox(height: context.hp(2)),

                    if (state.isLoading)
                      Padding(
                        padding: EdgeInsets.only(bottom: context.hp(1.5)),
                        child: const LinearProgressIndicator(),
                      ),

                    _CancellationPolicyContent(sections: data.sections),

                    SizedBox(height: context.hp(2)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CancellationPolicyTitle extends StatelessWidget {
  final String title;
  final String lastUpdated;

  const _CancellationPolicyTitle({
    required this.title,
    required this.lastUpdated,
  });

  static const Color iconColor = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEF4444), Color(0xFFDC2626), Color(0xFFB91C1C)],
        ),
        borderRadius: BorderRadius.circular(context.radius(20)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFDC2626).withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: context.wp(13),
            width: context.wp(13),
            decoration: BoxDecoration(
              color: context.appTheme.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(context.radius(16)),
              border: Border.all(
                color: context.appTheme.white.withValues(alpha: 0.25),
              ),
            ),
            child: Icon(
              Icons.cancel_outlined,
              color: context.appTheme.white,
              size: context.sp(25),
            ),
          ),

          SizedBox(width: context.wp(3.5)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(18),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.white,
                  ),
                ),

                SizedBox(height: context.hp(0.6)),

                Row(
                  children: [
                    Icon(
                      Icons.update_outlined,
                      size: context.sp(14),
                      color: context.appTheme.white.withValues(alpha: 0.5),
                    ),

                    SizedBox(width: context.wp(1.2)),

                    Expanded(
                      child: Text(
                        'Last updated: $lastUpdated',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(11.5),
                          fontWeight: FontWeight.w500,
                          color: context.appTheme.white.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

///
/// CONTENT CARD
///

class _CancellationPolicyContent extends StatelessWidget {
  final List sections;

  const _CancellationPolicyContent({required this.sections});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(22)),
        border: Border.all(color: context.appTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...List.generate(sections.length, (index) {
            final section = sections[index];

            return _CancellationPolicySection(
              heading: section.heading,
              content: section.content,
              email: section.email,
              phone: section.phone,
              isLast: index == sections.length - 1,
            );
          }),
        ],
      ),
    );
  }
}

///
/// SECTION
///

class _CancellationPolicySection extends StatelessWidget {
  final String heading;
  final String content;
  final String? email;
  final String? phone;
  final bool isLast;

  const _CancellationPolicySection({
    required this.heading,
    required this.content,
    required this.email,
    required this.phone,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : context.hp(2.2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: TextStyle(
              fontSize: context.sp(15.5),
              fontWeight: FontWeight.w700,
              color: context.appTheme.black,
              height: 1.3,
            ),
          ),

          SizedBox(height: context.hp(0.9)),

          _CancellationPolicyContentText(content: content),

          if (email != null || phone != null) ...[
            SizedBox(height: context.hp(1.2)),

            if (email != null)
              _CancellationPolicyContactRow(
                icon: Icons.email_outlined,
                text: email!,
              ),

            if (phone != null) ...[
              SizedBox(height: context.hp(0.7)),
              _CancellationPolicyContactRow(
                icon: Icons.phone_outlined,
                text: phone!,
              ),
            ],
          ],

          if (!isLast) ...[
            SizedBox(height: context.hp(2.2)),
            Divider(height: 1, color: context.appTheme.border),
          ],
        ],
      ),
    );
  }
}

///
/// CONTENT TEXT
///

class _CancellationPolicyContentText extends StatelessWidget {
  final String content;

  const _CancellationPolicyContentText({required this.content});

  @override
  Widget build(BuildContext context) {
    final lines = content.split('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        final text = line.trim();

        if (text.isEmpty) {
          return SizedBox(height: context.hp(0.7));
        }

        if (text.startsWith('- ')) {
          return Padding(
            padding: EdgeInsets.only(bottom: context.hp(0.7)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: context.hp(0.75),
                    right: context.wp(2),
                  ),
                  child: Container(
                    width: context.wp(1.5),
                    height: context.wp(1.5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: _CancellationPolicyTitle.iconColor,
                    ),
                  ),
                ),
                Expanded(
                  child: _CancellationPolicyFormattedText(
                    text: text.substring(2),
                  ),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.only(bottom: context.hp(0.7)),
          child: _CancellationPolicyFormattedText(text: text),
        );
      }).toList(),
    );
  }
}

///
/// BOLD MARKDOWN SUPPORT
///

class _CancellationPolicyFormattedText extends StatelessWidget {
  final String text;

  const _CancellationPolicyFormattedText({required this.text});

  @override
  Widget build(BuildContext context) {
    final parts = text.split('**');

    if (parts.length == 1) {
      return Text(
        text,
        style: TextStyle(
          fontSize: context.sp(13.5),
          fontWeight: FontWeight.w400,
          color: context.appTheme.black.withValues(alpha: 0.72),
          height: 1.65,
        ),
      );
    }

    final spans = <TextSpan>[];

    for (int i = 0; i < parts.length; i++) {
      spans.add(
        TextSpan(
          text: parts[i],
          style: TextStyle(
            fontSize: context.sp(13.5),
            fontWeight: i.isOdd ? FontWeight.w600 : FontWeight.w400,
            color: context.appTheme.black.withValues(alpha: 0.72),
            height: 1.65,
          ),
        ),
      );
    }

    return RichText(text: TextSpan(children: spans));
  }
}

///
/// CONTACT ROW
///

class _CancellationPolicyContactRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _CancellationPolicyContactRow({required this.icon, required this.text});

  static const Color iconColor = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3.5),
        vertical: context.hp(1.2),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(context.radius(13)),
        border: Border.all(color: iconColor.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(icon, size: context.sp(18), color: iconColor),

          SizedBox(width: context.wp(2.5)),

          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w500,
                color: context.appTheme.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CancellationPolicyError extends StatelessWidget {
  final String message;

  const _CancellationPolicyError({required this.message});

  static const Color iconColor = Color(0xFFDC2626);
  static const Color iconBackground = Color(0xFFFEF2F2);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(context.wp(6)),
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(24)),
            border: Border.all(color: context.appTheme.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: context.wp(18),
                width: context.wp(18),
                decoration: const BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cancel_outlined,
                  size: context.sp(28),
                  color: iconColor,
                ),
              ),

              SizedBox(height: context.hp(2)),

              Text(
                'Unable to load Cancellation Policy',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: context.sp(17),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.black,
                ),
              ),

              SizedBox(height: context.hp(1)),

              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w400,
                  color: context.appTheme.black.withValues(alpha: 0.6),
                  height: 1.5,
                ),
              ),

              SizedBox(height: context.hp(2.5)),

              SizedBox(
                width: double.infinity,
                height: context.hp(5.5),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.appTheme.error,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(12)),
                    ),
                  ),
                  onPressed: () {
                    context.read<LegalAndPoliciesBloc>().add(
                      const FetchLegalAndPolicies(
                        type: LegalPolicyType.cancellation,
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.refresh,
                    color: context.appTheme.white,
                    size: context.sp(18),
                  ),
                  label: Text(
                    'Try Again',
                    style: TextStyle(
                      color: context.appTheme.white,
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w600,
                    ),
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
