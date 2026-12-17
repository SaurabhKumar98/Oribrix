import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/domain/repository/profile/profile_repository.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';
import 'package:housizy/features/rmc/domain/repository/rmc_repository.dart';
import 'package:housizy/features/rmc/domain/rmc_rules.dart';
import 'package:housizy/features/rmc/presentation/bloc/quote/rmc_quote_bloc.dart';
import 'package:housizy/features/rmc/presentation/bloc/quote/rmc_quote_event.dart';
import 'package:housizy/features/rmc/presentation/bloc/quote/rmc_quote_state.dart';
import 'package:housizy/features/rmc/presentation/widgets/rmc_status_chip.dart';

class RmcQuoteScreen extends StatelessWidget {
  final String listingId;

  const RmcQuoteScreen({super.key, required this.listingId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          RmcQuoteBloc(sl<RmcRepository>(), sl<ProfileRepository>())
            ..add(RmcQuoteStarted(listingId)),
      child: const _RmcQuoteView(),
    );
  }
}

class _RmcQuoteView extends StatefulWidget {
  const _RmcQuoteView();

  @override
  State<_RmcQuoteView> createState() => _RmcQuoteViewState();
}

class _RmcQuoteViewState extends State<_RmcQuoteView> {
  final _formKey = GlobalKey<_QuoteFormState>();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RmcQuoteBloc, RmcQuoteState>(
      listenWhen: (previous, current) =>
          previous.errorTick != current.errorTick,
      listener: (context, state) {
        if (state.errorMessage.isNotEmpty) {
          AppToast.error(context, state.errorMessage);
        }
      },
      builder: (context, state) {
        final title = state.listing?.name.trim().isNotEmpty == true
            ? state.listing!.name
            : 'Request a quote';
        final showForm =
            state.listing != null && !state.submitted && !state.unavailable;
        return Scaffold(
          backgroundColor: context.appTheme.background,
          appBar: AppAppBar(title: title),
          body: _body(context, state),
          bottomNavigationBar: showForm ? _SubmitBar(formKey: _formKey) : null,
        );
      },
    );
  }

  Widget _body(BuildContext context, RmcQuoteState state) {
    if (state.isLoading && state.listing == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.unavailable ||
        (state.loadError.isNotEmpty && state.listing == null)) {
      return _Unavailable(message: state.loadError);
    }
    if (state.submitted) return _Success(state: state);
    if (state.listing == null) {
      return const _Unavailable(message: 'This provider is unavailable.');
    }
    return _QuoteForm(key: _formKey, state: state);
  }
}

class _QuoteForm extends StatefulWidget {
  final RmcQuoteState state;

  const _QuoteForm({super.key, required this.state});

  @override
  State<_QuoteForm> createState() => _QuoteFormState();
}

class _QuoteFormState extends State<_QuoteForm> {
  late final TextEditingController _quantityController;
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController();
    _nameController = TextEditingController(text: widget.state.contactName);
    _mobileController = TextEditingController(text: widget.state.contactMobile);
    _addressController = TextEditingController();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _nameController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final listing = state.listing!;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        context.wp(4),
        context.hp(1.5),
        context.wp(4),
        context.hp(2),
      ),
      children: [
        _ProviderCard(listing: listing),
        SizedBox(height: context.hp(1.4)),
        const _FollowUpNote(),
        if (state.optionsMessage.isNotEmpty) ...[
          SizedBox(height: context.hp(1.4)),
          _OptionsBanner(message: state.optionsMessage),
        ],
        SizedBox(height: context.hp(1.6)),
        _Section(
          title: 'Concrete grade',
          required: true,
          child: _ChoiceWrap(
            options: listing.gradeOptions,
            selectedKey: state.gradeKey,
            onSelected: (key) {
              context.read<RmcQuoteBloc>().add(RmcGradeSelected(key));
            },
          ),
        ),
        SizedBox(height: context.hp(1.4)),
        _Section(
          title: 'Quantity',
          required: true,
          child: TextField(
            controller: _quantityController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [_DecimalTextFormatter()],
            decoration: _fieldDecoration(
              context,
              hint: 'Enter quantity',
              suffix: listing.quantityUnit,
            ),
          ),
        ),
        SizedBox(height: context.hp(1.4)),
        _Section(
          title: 'Concrete pump',
          required: true,
          child: _ChoiceWrap(
            options: listing.pumpOptions,
            selectedKey: state.pumpKey,
            onSelected: (key) {
              context.read<RmcQuoteBloc>().add(RmcPumpSelected(key));
            },
          ),
        ),
        SizedBox(height: context.hp(1.4)),
        _Section(
          title: 'Pour date',
          required: true,
          child: _DateField(state: state),
        ),
        SizedBox(height: context.hp(1.4)),
        _Section(
          title: 'Your name',
          required: true,
          child: TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(context, hint: 'Name'),
          ),
        ),
        SizedBox(height: context.hp(1.4)),
        _Section(
          title: 'Mobile number',
          required: true,
          child: TextField(
            controller: _mobileController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              context,
              hint: '10-digit mobile number',
            ),
          ),
        ),
        SizedBox(height: context.hp(1.4)),
        _Section(
          title: 'Site address',
          required: true,
          child: TextField(
            controller: _addressController,
            minLines: 3,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: _fieldDecoration(
              context,
              hint: 'Site address with a landmark',
            ),
          ),
        ),
      ],
    );
  }
}

class _SubmitBar extends StatelessWidget {
  final GlobalKey<_QuoteFormState> formKey;

  const _SubmitBar({required this.formKey});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RmcQuoteBloc, RmcQuoteState>(
      buildWhen: (previous, current) =>
          previous.isSubmitting != current.isSubmitting,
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
                onPressed: state.isSubmitting
                    ? null
                    : () {
                        final form = formKey.currentState;
                        if (form == null) return;
                        context.read<RmcQuoteBloc>().add(
                          RmcQuoteSubmitted(
                            quantityText: form._quantityController.text,
                            name: form._nameController.text,
                            mobile: form._mobileController.text,
                            siteAddress: form._addressController.text,
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.appTheme.primary,
                  foregroundColor: context.appTheme.white,
                  disabledBackgroundColor: context.appTheme.border,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.radius(40)),
                  ),
                ),
                child: state.isSubmitting
                    ? SizedBox(
                        height: context.wp(5),
                        width: context.wp(5),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: context.appTheme.white,
                        ),
                      )
                    : Text(
                        'Request a quote',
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

class _ProviderCard extends StatelessWidget {
  final RmcListing listing;

  const _ProviderCard({required this.listing});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      padding: EdgeInsets.all(context.wp(3.5)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(20)),
        border: Border.all(color: theme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuoteLogo(url: listing.logoUrl),
          SizedBox(width: context.wp(3)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  listing.name.isEmpty ? 'Ready-mix provider' : listing.name,
                  style: TextStyle(
                    fontSize: context.sp(16),
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
                if (listing.category.isNotEmpty) ...[
                  SizedBox(height: context.hp(0.35)),
                  Text(
                    listing.category,
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w700,
                      color: theme.primary,
                    ),
                  ),
                ],
                if (listing.location.isNotEmpty) ...[
                  SizedBox(height: context.hp(0.35)),
                  Text(
                    listing.location,
                    style: TextStyle(
                      fontSize: context.sp(12.5),
                      color: theme.textSecondary,
                    ),
                  ),
                ],
                if (listing.description.isNotEmpty) ...[
                  SizedBox(height: context.hp(0.6)),
                  Text(
                    listing.description,
                    style: TextStyle(
                      fontSize: context.sp(13),
                      height: 1.4,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FollowUpNote extends StatelessWidget {
  const _FollowUpNote();

  @override
  Widget build(BuildContext context) {
    return Text(
      'The Oribrix RMC team follows up by phone, WhatsApp, or site visit.',
      style: TextStyle(
        fontSize: context.sp(13),
        height: 1.4,
        fontWeight: FontWeight.w500,
        color: context.appTheme.textSecondary,
      ),
    );
  }
}

class _OptionsBanner extends StatelessWidget {
  final String message;

  const _OptionsBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(3.4)),
      decoration: BoxDecoration(
        color: theme.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(context.radius(16)),
      ),
      child: Text(
        message,
        style: TextStyle(
          fontSize: context.sp(13),
          height: 1.4,
          fontWeight: FontWeight.w600,
          color: theme.textPrimary,
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final bool required;
  final Widget child;

  const _Section({
    required this.title,
    required this.required,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: title,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w800,
              color: context.appTheme.textPrimary,
            ),
            children: [
              if (required)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: context.appTheme.error),
                ),
            ],
          ),
        ),
        SizedBox(height: context.hp(0.8)),
        child,
      ],
    );
  }
}

class _ChoiceWrap extends StatelessWidget {
  final List<RmcOption> options;
  final String? selectedKey;
  final ValueChanged<String> onSelected;

  const _ChoiceWrap({
    required this.options,
    required this.selectedKey,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return Text(
        'No choices are available for this provider right now.',
        style: TextStyle(
          fontSize: context.sp(13),
          color: context.appTheme.textSecondary,
        ),
      );
    }
    return Wrap(
      spacing: context.wp(2),
      runSpacing: context.hp(1),
      children: [
        for (final option in options)
          _ChoiceChip(
            label: option.label,
            selected: option.key == selectedKey,
            onTap: () => onSelected(option.key),
          ),
      ],
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Material(
      color: selected ? theme.navy : theme.white,
      borderRadius: BorderRadius.circular(context.radius(20)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.radius(20)),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(3.4),
            vertical: context.hp(1),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.radius(20)),
            border: Border.all(color: selected ? theme.navy : theme.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: context.sp(13),
              fontWeight: FontWeight.w700,
              color: selected ? theme.white : theme.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final RmcQuoteState state;

  const _DateField({required this.state});

  @override
  Widget build(BuildContext context) {
    final earliest = state.listing?.earliestPourDate;
    final selected = state.pourDate;
    return InkWell(
      onTap: () => _pickDate(context),
      borderRadius: BorderRadius.circular(context.radius(16)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(4),
          vertical: context.hp(1.7),
        ),
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(16)),
          border: Border.all(color: context.appTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    selected == null
                        ? 'Select pour date'
                        : formatPourDate(formatIndiaDate(selected)),
                    style: TextStyle(
                      fontSize: context.sp(15),
                      fontWeight: FontWeight.w500,
                      color: selected == null
                          ? context.appTheme.textSecondary
                          : context.appTheme.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_month_outlined,
                  color: context.appTheme.textSecondary,
                  size: context.sp(20),
                ),
              ],
            ),
            if (earliest != null) ...[
              SizedBox(height: context.hp(0.6)),
              Text(
                'Earliest ${formatPourDate(formatIndiaDate(earliest))}',
                style: TextStyle(
                  fontSize: context.sp(12),
                  fontWeight: FontWeight.w600,
                  color: context.appTheme.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final earliest = state.listing?.earliestPourDate ?? indiaToday();
    var initial = state.pourDate ?? earliest;
    if (initial.isBefore(earliest)) initial = earliest;
    var last = DateTime(earliest.year + 2, earliest.month, earliest.day);
    if (!last.isAfter(earliest)) last = earliest.add(const Duration(days: 1));

    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: earliest,
      lastDate: last,
      helpText: 'Pour date',
    );
    if (selected == null || !context.mounted) return;
    context.read<RmcQuoteBloc>().add(RmcPourDateSelected(selected));
  }
}

class _Success extends StatelessWidget {
  final RmcQuoteState state;

  const _Success({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final status = state.lead?.status ?? 'PENDING';
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(6),
                vertical: context.hp(2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: theme.success,
                    size: context.sp(56),
                  ),
                  SizedBox(height: context.hp(1.6)),
                  Text(
                    'Quote request received',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: context.sp(20),
                      fontWeight: FontWeight.w800,
                      color: theme.textPrimary,
                    ),
                  ),
                  SizedBox(height: context.hp(1)),
                  RmcStatusChip(status: status),
                  SizedBox(height: context.hp(1.2)),
                  Text(
                    'The Oribrix RMC team will follow up by phone, WhatsApp, or site visit.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: context.sp(14),
                      height: 1.45,
                      color: theme.textSecondary,
                    ),
                  ),
                  SizedBox(height: context.hp(2.4)),
                  SizedBox(
                    width: double.infinity,
                    height: context.hp(6.2),
                    child: ElevatedButton(
                      onPressed: () => context.push(AppRoutes.rmcRequests),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primary,
                        foregroundColor: theme.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            context.radius(40),
                          ),
                        ),
                      ),
                      child: Text(
                        'View requests',
                        style: TextStyle(
                          fontSize: context.sp(15),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Back to providers'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Unavailable extends StatelessWidget {
  final String message;

  const _Unavailable({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.wp(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.foundation_outlined,
              size: context.sp(40),
              color: context.appTheme.navy,
            ),
            SizedBox(height: context.hp(1.2)),
            Text(
              message.isEmpty ? 'This provider is unavailable.' : message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(15),
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: context.appTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuoteLogo extends StatelessWidget {
  final String url;

  const _QuoteLogo({required this.url});

  @override
  Widget build(BuildContext context) {
    final size = context.wp(16);
    final radius = BorderRadius.circular(context.radius(14));
    if (url.isEmpty) return _fallback(context, size, radius);
    return AppCachedImage(
      imageUrl: url,
      width: size,
      height: size,
      borderRadius: radius,
      errorWidget: _fallback(context, size, radius),
    );
  }

  Widget _fallback(BuildContext context, double size, BorderRadius radius) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.appTheme.primary.withValues(alpha: 0.08),
        borderRadius: radius,
      ),
      child: Icon(
        Icons.foundation_outlined,
        color: context.appTheme.primary,
        size: context.sp(26),
      ),
    );
  }
}

class _DecimalTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty || RegExp(r'^\d*\.?\d{0,2}$').hasMatch(text)) {
      return newValue;
    }
    return oldValue;
  }
}

InputDecoration _fieldDecoration(
  BuildContext context, {
  required String hint,
  String suffix = '',
}) {
  final theme = context.appTheme;
  return InputDecoration(
    hintText: hint,
    suffixText: suffix.trim().isEmpty ? null : suffix.trim(),
    filled: true,
    fillColor: theme.white,
    hintStyle: TextStyle(
      color: theme.hintText,
      fontSize: context.sp(14),
      fontWeight: FontWeight.w400,
    ),
    suffixStyle: TextStyle(
      color: theme.textPrimary,
      fontSize: context.sp(14),
      fontWeight: FontWeight.w700,
    ),
    contentPadding: EdgeInsets.symmetric(
      horizontal: context.wp(4),
      vertical: context.hp(1.6),
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.radius(16)),
      borderSide: BorderSide(color: theme.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.radius(16)),
      borderSide: BorderSide(color: theme.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.radius(16)),
      borderSide: BorderSide(color: theme.primary, width: 1.2),
    ),
  );
}
