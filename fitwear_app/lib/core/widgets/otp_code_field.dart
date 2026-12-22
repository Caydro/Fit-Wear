import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// One-time code input: a single hidden text field drawn as boxes, so paste,
/// SMS autofill and screen readers work like a normal field.
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    required this.length,
    required this.onCompleted,
    required this.semanticLabel,
    super.key,
    this.onChanged,
    this.hasError = false,
    this.enabled = true,
  });

  final int length;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final String semanticLabel;
  final bool hasError;
  final bool enabled;

  @override
  State<OtpCodeField> createState() => OtpCodeFieldState();
}

class OtpCodeFieldState extends State<OtpCodeField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  void clear() {
    _controller.clear();
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final code = _controller.text;
    return Semantics(
      label: widget.semanticLabel,
      textField: true,
      child: GestureDetector(
        onTap: _focusNode.requestFocus,
        child: Stack(
          children: [
            Opacity(
              opacity: 0,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                enabled: widget.enabled,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                onChanged: (value) {
                  setState(() {});
                  widget.onChanged?.call(value);
                  if (value.length == widget.length) widget.onCompleted(value);
                },
              ),
            ),
            // Codes read left to right in every language.
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < widget.length; i++)
                    // Boxes shrink together when six don't fit (small phones).
                    Flexible(
                      child: Container(
                        width: AppSizes.minTapTarget,
                        height: AppSizes.buttonHeight + AppSpacing.xs,
                        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(AppRadii.input),
                          border: Border.all(
                            width: i == code.length && _focusNode.hasFocus ? 2 : 1,
                            color: widget.hasError
                                ? colors.error
                                : (i == code.length && _focusNode.hasFocus
                                      ? colors.primary
                                      : colors.outlineVariant),
                          ),
                        ),
                        child: Text(
                          i < code.length ? code[i] : '',
                          style: context.textStyles.headlineSmall,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
