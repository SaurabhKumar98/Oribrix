// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:path_provider/path_provider.dart';

// class InvoiceDownloadService {
//   final Dio _dio;

//   InvoiceDownloadService(this._dio);

//   Future<String> downloadInvoice({
//     required String url,
//     required String fileName,
//     void Function(double progress)? onProgress,
//   }) async {
//     final directory = await _getDownloadDirectory();

//     final filePath = '${directory.path}/$fileName';

//     await _dio.download(
//       url,
//       filePath,
//       onReceiveProgress: (received, total) {
//         if (total > 0) {
//           onProgress?.call(received / total);
//         }
//       },
//     );

//     return filePath;
//   }

//   Future<Directory> _getDownloadDirectory() async {
//     if (Platform.isAndroid) {
//       final directory = Directory('/storage/emulated/0/Download');

//       if (!await directory.exists()) {
//         await directory.create(recursive: true);
//       }

//       return directory;
//     }

//     if (Platform.isIOS) {
//       return getApplicationDocumentsDirectory();
//     }

//     return getApplicationDocumentsDirectory();
//   }
// }

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

class InvoiceDownloadService {
  final Dio _dio;

  InvoiceDownloadService(this._dio);

  Future<void> downloadAndOpenInvoice({
    required String url,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    final directory = await _getDownloadDirectory();

    final filePath = '${directory.path}/$fileName';

    await _dio.download(
      url,
      filePath,
      onReceiveProgress: (received, total) {
        if (total > 0) {
          onProgress?.call(received / total);
        }
      },
    );

    final result = await OpenFilex.open(filePath, type: 'application/pdf');

    if (result.type != ResultType.done) {
      throw Exception(
        result.message.isNotEmpty ? result.message : 'Unable to open invoice',
      );
    }
  }

  Future<Directory> _getDownloadDirectory() async {
    if (Platform.isAndroid) {
      final directory = Directory('/storage/emulated/0/Download');

      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      return directory;
    }

    return getApplicationDocumentsDirectory();
  }
}
