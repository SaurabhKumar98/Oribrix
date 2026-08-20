import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/services/file/invoice_download_service.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_toast.dart';

class DownloadInvoiceButton extends StatefulWidget {
  final String link;
  final String orderId;

  const DownloadInvoiceButton({required this.link, required this.orderId});

  @override
  State<DownloadInvoiceButton> createState() => _DownloadInvoiceButtonState();
}

class _DownloadInvoiceButtonState extends State<DownloadInvoiceButton> {
  bool _loading = false;
  double _progress = 0;

  Future<void> _downloadInvoice() async {
    debugPrint("Invoice Link:${widget.link}");
    if (_loading) return;

    if (widget.link.trim().isEmpty) {
      AppToast.error(context, 'Invoice is not available');
      return;
    }

    setState(() {
      _loading = true;
      _progress = 0;
    });

    try {
      final service = InvoiceDownloadService(Dio());

      await service.downloadAndOpenInvoice(
        url: widget.link,
        fileName: 'Oribrix_Invoice_${widget.orderId}.pdf',
        onProgress: (progress) {
          if (!mounted) return;

          setState(() {
            _progress = progress;
          });
        },
      );

      if (!mounted) return;

      AppToast.success(context, 'Opening invoice...');
    } catch (e) {
      if (!mounted) return;

      AppToast.error(context, 'Unable to open invoice');

      debugPrint('Invoice error: $e');
    } finally {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _downloadInvoice,
      borderRadius: BorderRadius.circular(context.radius(50)),
      child: Container(
        width: context.wp(12),
        height: context.wp(12),
        decoration: BoxDecoration(
          color: context.appTheme.primary,
          shape: BoxShape.circle,
        ),
        child: _loading
            ? Padding(
                padding: EdgeInsets.all(context.wp(3)),
                child: CircularProgressIndicator(
                  value: _progress > 0 ? _progress : null,
                  strokeWidth: 2,
                  color: context.appTheme.white,
                ),
              )
            : Icon(
                Icons.download_rounded,
                color: context.appTheme.white,
                size: context.sp(22),
              ),
      ),
    );
  }
}
