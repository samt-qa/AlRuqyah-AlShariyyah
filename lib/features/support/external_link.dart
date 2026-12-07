import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../shared/widgets/app_toast.dart';
import 'support_strings.dart';

/// Opens [uri] outside the app (browser, PayPal, mail…); shows a toast when nothing can handle it.
Future<void> openExternalLink(BuildContext context, Uri uri) async {
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    AppToast.show(context, SupportStrings.openFailed, icon: Icons.link_off_rounded);
  }
}
