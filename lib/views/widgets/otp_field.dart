import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:totalx/core/constants/app_colors.dart';

/// Code boxes drawn over one invisible TextField, so paste, backspace and
/// SMS autofill work without juggling six controllers.
class OtpField extends StatefulWidget {
  const OtpField({
    super.key,
    this.controller,
    this.focusNode,
    this.length = 6,
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
  });

  /// Optional. Pass one to read or clear the code from outside.
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final int length;
  final ValueChanged<String>? onChanged;

  /// Called when an edit leaves all the boxes filled.
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onSubmitted;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  // Created only when the parent doesn't supply them.
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _handleChanged(String code) {
    widget.onChanged?.call(code);
    if (code.length == widget.length) widget.onCompleted?.call(code);
  }

  @override
  Widget build(BuildContext context) {
    final length = widget.length;

    return SizedBox(
      height: _OtpBox.height.h,
      child: Stack(
        children: [
          ListenableBuilder(
            listenable: Listenable.merge([_controller, _focus]),
            builder: (context, _) {
              final code = _controller.text;
              final active = code.length.clamp(0, length - 1);

              return Row(
                spacing: 10.w,
                children: [
                  for (var i = 0; i < length; i++)
                    Expanded(
                      child: _OtpBox(
                        digit: i < code.length ? code[i] : '',
                        active: _focus.hasFocus && i == active,
                      ),
                    ),
                ],
              );
            },
          ),
          Positioned.fill(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              autofocus: true,
              expands: true,
              maxLines: null,
              showCursor: false,
              style: const TextStyle(color: Colors.transparent, fontSize: 1),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(length),
              ],
              decoration: const InputDecoration.collapsed(hintText: null),
              onChanged: _handleChanged,
              onSubmitted: widget.onSubmitted,
              // Keep typing at the end, wherever the user taps.
              onTap: () => _controller.selection =
                  TextSelection.collapsed(offset: _controller.text.length),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({required this.digit, required this.active});

  static const height = 58.0;

  final String digit;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height.h,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: active ? AppColors.primaryLink : AppColors.otpBorder,
          width: active ? 2.w : 1.w,
        ),
      ),
      child: active && digit.isEmpty
          ? SizedBox(
              width: 2.w,
              height: 24.h,
              child: const ColoredBox(color: AppColors.primaryLink),
            )
          : Text(
              digit,
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.darkNavy,
              ),
            ),
    );
  }
}
