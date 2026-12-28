import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'link_opener.g.dart';

/// Public web pages the app links to.
abstract final class DdLinks {
  static final terms = Uri.https('doubledat.co', '/terms/');
  static final privacy = Uri.https('doubledat.co', '/privacy/');
  static final cookies = Uri.https('doubledat.co', '/cookies/');
}

/// Opens web pages outside the app.
abstract interface class LinkOpener {
  /// Returns false if the page couldn't be opened. Never throws.
  Future<bool> open(Uri url);
}

class BrowserLinkOpener implements LinkOpener {
  const BrowserLinkOpener();

  @override
  Future<bool> open(Uri url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}

@Riverpod(keepAlive: true)
LinkOpener linkOpener(Ref ref) => const BrowserLinkOpener();
