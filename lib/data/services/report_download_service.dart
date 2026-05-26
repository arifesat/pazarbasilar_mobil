import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Helper around report-export downloads — writes the binary payload to a
/// temp directory and triggers the native share sheet so the user can save
/// it to Drive / send via WhatsApp / etc. Caller passes in the bytes and a
/// suggested file name; this class doesn't know about the API or how the
/// file was produced.
class ReportDownloadService {
  /// Persists [bytes] under the OS temp directory with [fileName] and opens
  /// the platform share sheet. Returns the absolute path of the written
  /// file, mainly for tests / diagnostics.
  static Future<String> saveAndShare({
    required List<int> bytes,
    required String fileName,
    String? mimeSubject,
  }) async {
    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}${Platform.pathSeparator}$fileName';
    final file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);

    await Share.shareXFiles(
      [XFile(filePath)],
      subject: mimeSubject ?? fileName,
    );
    return filePath;
  }
}
