import 'package:injectable/injectable.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the system share sheet. Wraps share_plus.
abstract interface class ShareService {
  Future<void> shareLink(String text, Uri link);
}

/// Opens the phone's share sheet.
@LazySingleton(as: ShareService)
class SharePlusService implements ShareService {
  @override
  Future<void> shareLink(String text, Uri link) =>
      SharePlus.instance.share(ShareParams(text: '$text\n$link'));
}
