import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/url_launcher.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/models/policies/legal_policy_type.dart';
import 'package:housizy/features/profile/domain/repository/policies/legal_and_policies_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/policies/legal_and_policies_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/policies/legal_and_policies_event.dart';
import 'package:housizy/features/profile/presentation/bloc/policies/legal_and_policies_state.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LegalAndPoliciesBloc(sl<LegalAndPoliciesRepository>())
        ..add(
          const FetchLegalAndPolicies(type: LegalPolicyType.termsAndConditions),
        ),
      child: const _TermsAndConditionsView(),
    );
  }
}

class _TermsAndConditionsView extends StatelessWidget {
  const _TermsAndConditionsView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LegalAndPoliciesBloc, LegalAndPoliciesState>(
      builder: (context, state) {
        if (state.isLoading && state.policyData == null) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: const AppAppBar(title: 'Terms & Conditions'),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (state.errorMessage != null && state.policyData == null) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: const AppAppBar(title: 'Terms & Conditions'),
            body: _TermsAndConditionsError(message: state.errorMessage!),
          );
        }

        final data = state.policyData;

        if (data == null) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: const AppAppBar(title: 'Terms & Conditions'),
            body: const Center(child: Text('Terms & Conditions not available')),
          );
        }

        return Scaffold(
          backgroundColor: context.appTheme.background,
          appBar: AppAppBar(
            title: data.title.isEmpty ? 'Terms & Conditions' : data.title,
          ),
          body: SafeArea(
            top: false,
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<LegalAndPoliciesBloc>().add(
                  const FetchLegalAndPolicies(
                    type: LegalPolicyType.termsAndConditions,
                  ),
                );
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(context.wp(4)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TermsAndConditionsHeader(
                      title: data.title.isEmpty
                          ? 'Terms & Conditions'
                          : data.title,
                      lastUpdated: data.lastUpdated,
                    ),

                    SizedBox(height: context.hp(2)),

                    if (state.isLoading)
                      Padding(
                        padding: EdgeInsets.only(bottom: context.hp(1.5)),
                        child: const LinearProgressIndicator(),
                      ),

                    _TermsAndConditionsContent(sections: data.sections),

                    SizedBox(height: context.hp(3)),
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

class _TermsAndConditionsHeader extends StatelessWidget {
  final String title;
  final String lastUpdated;

  const _TermsAndConditionsHeader({
    required this.title,
    required this.lastUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.radius(20)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.purple,
            Colors.purple.withValues(alpha: 0.85),
            Colors.purple.withValues(alpha: 0.7),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
              Icons.description_outlined,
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
                    fontSize: context.sp(19),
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
                      color: context.appTheme.white.withValues(alpha: 0.8),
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
                          color: context.appTheme.white.withValues(alpha: 0.8),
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

class _TermsAndConditionsContent extends StatelessWidget {
  final List sections;

  const _TermsAndConditionsContent({required this.sections});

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
            color: context.appTheme.black.withValues(alpha: 0.025),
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

            return _TermsAndConditionsSection(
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

class _TermsAndConditionsSection extends StatelessWidget {
  final String heading;
  final String content;
  final String? email;
  final String? phone;
  final bool isLast;

  const _TermsAndConditionsSection({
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

          _TermsAndConditionsContentText(content: content),

          if (email != null || phone != null) ...[
            SizedBox(height: context.hp(1.2)),

            if (email != null)
              InkWell(
                onTap: () {
                  openEmail(context, email ?? '');
                },
                child: _TermsAndConditionsContactRow(
                  icon: Icons.email_outlined,
                  text: email!,
                ),
              ),

            if (phone != null) ...[
              SizedBox(height: context.hp(0.7)),
              InkWell(
                onTap: () {
                  openContact(context, phone ?? '');
                },
                child: _TermsAndConditionsContactRow(
                  icon: Icons.phone_outlined,
                  text: phone!,
                ),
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

class _TermsAndConditionsContentText extends StatelessWidget {
  final String content;

  const _TermsAndConditionsContentText({required this.content});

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
                    decoration: const BoxDecoration(shape: BoxShape.circle),
                  ),
                ),

                Expanded(
                  child: _TermsAndConditionsFormattedText(
                    text: text.substring(2),
                  ),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.only(bottom: context.hp(0.7)),
          child: _TermsAndConditionsFormattedText(text: text),
        );
      }).toList(),
    );
  }
}

class _TermsAndConditionsFormattedText extends StatelessWidget {
  final String text;

  const _TermsAndConditionsFormattedText({required this.text});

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

class _TermsAndConditionsContactRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _TermsAndConditionsContactRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      child: Row(
        children: [
          Icon(icon, size: context.sp(18), color: context.appTheme.primary),

          SizedBox(width: context.wp(2.5)),

          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w500,
                color: context.appTheme.primary.withValues(alpha: 0.88),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TermsAndConditionsError extends StatelessWidget {
  final String message;

  const _TermsAndConditionsError({required this.message});

  static const Color iconColor = Color(0xFF2563EB);
  static const Color iconBackground = Color(0xFFEFF6FF);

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
                child: const Icon(
                  Icons.description_outlined,
                  size: 32,
                  color: iconColor,
                ),
              ),

              SizedBox(height: context.hp(2)),

              Text(
                'Unable to load Terms & Conditions',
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
                  onPressed: () {
                    context.read<LegalAndPoliciesBloc>().add(
                      const FetchLegalAndPolicies(
                        type: LegalPolicyType.termsAndConditions,
                      ),
                    );
                  },
                  icon: Icon(Icons.refresh, size: context.sp(18)),
                  label: Text(
                    'Try Again',
                    style: TextStyle(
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
