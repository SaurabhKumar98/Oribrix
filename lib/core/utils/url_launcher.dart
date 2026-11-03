import 'package:flutter/material.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> openDocument(BuildContext context, String documentUrl) async {
  final url = documentUrl.trim();

  if (url.isEmpty) {
    return;
  }

  final uri = Uri.tryParse(url);

  if (uri == null || !uri.hasScheme) {
    AppToast.error(context, "Invalid document URL");
    return;
  }

  try {
    // Custom Tabs / SFSafariViewController — stays in-app, no WebView plugin.
    var launched = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);

    if (!launched) {
      launched = await launchUrl(uri, mode: LaunchMode.inAppWebView);
    }

    if (!launched && context.mounted) {
      AppToast.error(context, 'Unable to open document');
    }
  } catch (e) {
    debugPrint('Open document error: $e');

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.inAppWebView);
      if (!launched && context.mounted) {
        AppToast.error(context, 'Unable to open document');
      }
    } catch (e2) {
      debugPrint('Open document fallback error: $e2');
      if (context.mounted) {
        AppToast.error(context, 'Unable to open document');
      }
    }
  }
}

Future<void> openEmail(BuildContext context, String email) async {
  final value = email.trim();

  if (value.isEmpty) {
    return;
  }

  final uri = Uri(scheme: 'mailto', path: value);

  try {
    final launched = await launchUrl(uri);

    if (!launched && context.mounted) {
      AppToast.error(context, 'Unable to open email');
    }
  } catch (e) {
    debugPrint('Open email error: $e');

    if (context.mounted) {
      AppToast.error(context, 'Unable to open email');
    }
  }
}

Future<void> openContact(BuildContext context, String phone) async {
  final value = phone.trim();

  if (value.isEmpty) {
    return;
  }

  final uri = Uri(scheme: 'tel', path: value);

  try {
    final launched = await launchUrl(uri);

    if (!launched && context.mounted) {
      AppToast.error(context, 'Unable to open contact');
    }
  } catch (e) {
    debugPrint('Open contact error: $e');

    if (context.mounted) {
      AppToast.error(context, 'Unable to open contact');
    }
  }
}
