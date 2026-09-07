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

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          LegalAndPoliciesBloc(sl<LegalAndPoliciesRepository>())
            ..add(const FetchLegalAndPolicies(type: LegalPolicyType.privacy)),
      child: const _PrivacyPolicyView(),
    );
  }
}

class _PrivacyPolicyView extends StatelessWidget {
  const _PrivacyPolicyView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LegalAndPoliciesBloc, LegalAndPoliciesState>(
      builder: (context, state) {
        if (state.isLoading && state.policyData == null) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: const AppAppBar(title: 'Privacy Policy'),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (state.errorMessage != null && state.policyData == null) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: const AppAppBar(title: 'Privacy Policy'),
            body: _PrivacyPolicyError(message: state.errorMessage ?? ''),
          );
        }

        final data = state.policyData;

        if (data == null) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: const AppAppBar(title: 'Privacy Policy'),
            body: const Center(child: Text('Privacy Policy not available')),
          );
        }

        return Scaffold(
          backgroundColor: context.appTheme.background,

          appBar: AppAppBar(
            title: data.title.isEmpty ? 'Privacy Policy' : data.title,
          ),

          body: RefreshIndicator(
            onRefresh: () async {
              context.read<LegalAndPoliciesBloc>().add(
                const FetchLegalAndPolicies(type: LegalPolicyType.privacy),
              );
            },
            child: SingleChildScrollView(
              padding: EdgeInsets.all(context.radius(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PrivacyPolicyHeader(
                    title: data.title,
                    lastUpdated: data.lastUpdated,
                  ),

                  SizedBox(height: context.hp(2.5)),

                  if (state.isLoading)
                    Padding(
                      padding: EdgeInsets.only(bottom: context.hp(1.5)),
                      child: const LinearProgressIndicator(),
                    ),

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      borderRadius: BorderRadius.circular(context.radius(24)),
                      border: Border.all(color: context.appTheme.border),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(4),
                      vertical: context.hp(2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...List.generate(data.sections.length, (index) {
                          final section = data.sections[index];

                          return _PrivacyPolicySection(
                            heading: section.heading,
                            content: section.content,
                            email: section.email,
                            phone: section.phone,
                            isLast: index == data.sections.length - 1,
                          );
                        }),
                      ],
                    ),
                  ),

                  SizedBox(height: context.hp(2)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PrivacyPolicyHeader extends StatelessWidget {
  final String title;
  final String lastUpdated;

  const _PrivacyPolicyHeader({required this.title, required this.lastUpdated});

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
            context.appTheme.primary,
            context.appTheme.primary.withValues(alpha: 0.85),
            context.appTheme.primary.withValues(alpha: 0.7),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.primary.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon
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
              Icons.privacy_tip_outlined,
              color: context.appTheme.white,
              size: context.sp(25),
            ),
          ),

          SizedBox(width: context.wp(3.5)),

          // Title + Date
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

class _PrivacyPolicySection extends StatelessWidget {
  final String heading;
  final String content;
  final String? email;
  final String? phone;
  final bool isLast;

  const _PrivacyPolicySection({
    required this.heading,
    required this.content,
    required this.email,
    required this.phone,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : context.hp(2.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w600,
              color: context.appTheme.black,
            ),
          ),

          SizedBox(height: context.hp(1)),

          _PolicyContent(content: content),

          if (email != null || phone != null) ...[
            SizedBox(height: context.hp(1.5)),

            if (email != null)
              InkWell(
                onTap: () {
                  openEmail(context, email ?? '');
                },
                child: _ContactRow(icon: Icons.email_outlined, text: email!),
              ),

            if (phone != null) ...[
              SizedBox(height: context.hp(1)),
              InkWell(
                onTap: () {
                  openContact(context, phone ?? '');
                },
                child: _ContactRow(icon: Icons.phone_outlined, text: phone!),
              ),
            ],
          ],

          if (!isLast) ...[
            SizedBox(height: context.hp(2)),
            Divider(height: 1, color: context.appTheme.border),
          ],
        ],
      ),
    );
  }
}

class _PolicyContent extends StatelessWidget {
  final String content;

  const _PolicyContent({required this.content});

  @override
  Widget build(BuildContext context) {
    final lines = content.split('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        final text = line.trim();

        if (text.isEmpty) {
          return SizedBox(height: context.hp(0.8));
        }

        if (text.startsWith('- ')) {
          return Padding(
            padding: EdgeInsets.only(bottom: context.hp(0.8)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: context.hp(0.8),
                    right: context.wp(2),
                  ),
                  child: Container(
                    width: context.wp(1.5),
                    height: context.wp(1.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.appTheme.primary,
                    ),
                  ),
                ),

                Expanded(child: _FormattedText(text: text.substring(2))),
              ],
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.only(bottom: context.hp(0.8)),
          child: _FormattedText(text: text),
        );
      }).toList(),
    );
  }
}

class _FormattedText extends StatelessWidget {
  final String text;

  const _FormattedText({required this.text});

  @override
  Widget build(BuildContext context) {
    final parts = text.split('**');

    if (parts.length == 1) {
      return Text(
        text,
        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: FontWeight.w400,
          color: context.appTheme.black.withValues(alpha: 0.72),
        ),
      );
    }

    final spans = <TextSpan>[];

    for (int i = 0; i < parts.length; i++) {
      spans.add(
        TextSpan(
          text: parts[i],
          style: TextStyle(
            fontSize: context.sp(13),
            fontWeight: i.isOdd ? FontWeight.w600 : FontWeight.w400,
            color: context.appTheme.black.withValues(alpha: 0.72),
          ),
        ),
      );
    }

    return RichText(text: TextSpan(children: spans));
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ContactRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      child: Row(
        children: [
          Icon(icon, size: context.sp(19), color: context.appTheme.primary),

          SizedBox(width: context.wp(2.5)),

          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w500,
                color: context.appTheme.primary.withValues(alpha: 0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyPolicyError extends StatelessWidget {
  final String message;

  const _PrivacyPolicyError({required this.message});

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
                decoration: BoxDecoration(
                  color: context.appTheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.privacy_tip_outlined,
                  size: context.sp(32),
                  color: context.appTheme.primary,
                ),
              ),

              SizedBox(height: context.hp(2)),

              Text(
                'Unable to load Privacy Policy',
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

              SizedBox(
                width: double.infinity,
                height: context.hp(5.5),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.appTheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(12)),
                    ),
                  ),
                  onPressed: () {
                    context.read<LegalAndPoliciesBloc>().add(
                      const FetchLegalAndPolicies(
                        type: LegalPolicyType.privacy,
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
