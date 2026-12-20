import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class DeviceRuntimeDatasource {
  const DeviceRuntimeDatasource();

  Future<void> copyToClipboard(String text) async {
    await Clipboard.setData(
      ClipboardData(text: text),
    );
  }

  Future<String?> getClipboardData() async {
    final clipboardData = await Clipboard.getData('text/plain');

    return clipboardData?.text;
  }

  Future<void> openUrl(String url) async {
    final uri = Uri.tryParse(url);

    if (uri == null) {
      throw ArgumentError.value(url, 'url', 'is invalid');
    }

    final wasOpened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (wasOpened == false) {
      throw StateError('Could not open $url');
    }
  }
}
