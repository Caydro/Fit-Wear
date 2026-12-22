import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart';

/// Text a member wrote. It reads in its own direction (an English description in the Arabic
/// app keeps its full stops at the end) but lines up with the rest of the page.
class UserText extends StatelessWidget {
  const UserText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Text(
      text,
      style: style,
      textDirection: Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr,
      textAlign: Directionality.of(context) == TextDirection.rtl ? TextAlign.right : TextAlign.left,
    ),
  );
}
