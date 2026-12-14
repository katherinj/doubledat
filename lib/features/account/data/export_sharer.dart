import 'dart:convert';
import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'export_sharer.g.dart';

/// Hands a data export to the system share sheet, so the person chooses where it goes.
abstract interface class ExportSharer {
  /// [origin] anchors the share popover on iPad.
  Future<void> share(String json, {required DateTime now, Rect? origin});
}

class SystemExportSharer implements ExportSharer {
  @override
  Future<void> share(String json, {required DateTime now, Rect? origin}) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(utf8.encode(json), mimeType: 'application/json')],
        fileNameOverrides: [exportFileName(now)],
        sharePositionOrigin: origin,
      ),
    );
  }
}

/// `double-dat-data-2026-12-13.json`. Exposed for tests.
String exportFileName(DateTime now) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'double-dat-data-${now.year}-${two(now.month)}-${two(now.day)}.json';
}

@Riverpod(keepAlive: true)
ExportSharer exportSharer(Ref ref) => SystemExportSharer();
