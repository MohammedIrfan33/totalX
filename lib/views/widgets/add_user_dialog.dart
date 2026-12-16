import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:totalx/core/constants/app_colors.dart';
import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/utils/validators.dart';
import 'package:totalx/data/models/user_model.dart';
import 'package:totalx/views/widgets/labeled_text_field.dart';

/// Pops with the new [AppUser], or null if cancelled.
class AddUserDialog extends StatefulWidget {
  const AddUserDialog({super.key, this.onPickPhoto});

  /// Open the camera or gallery and return the chosen image.
  final Future<ImageProvider?> Function()? onPickPhoto;

  @override
  State<AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _phone = TextEditingController();
  ImageProvider? _photo;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final photo = await widget.onPickPhoto?.call();
    if (photo != null && mounted) setState(() => _photo = photo);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      AppUser(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: _name.text.trim(),
        age: int.parse(_age.text),
        phone: _phone.text.trim(),
        photo: _photo,
        photoPath: _photo is FileImage ? (_photo! as FileImage).file.path : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.all(17.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17.r)),
      child: SizedBox(
        width: 356.w,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(9.w, 22.h, 9.w, 26.h),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.addNewUserTitle,
                  style: TextStyle(
                    fontSize: 13.sp,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                SizedBox(height: 15.h),
                Center(
                  child: _PhotoPicker(photo: _photo, onTap: _pickPhoto),
                ),
                SizedBox(height: 13.h),
                LabeledTextField(
                  label: AppStrings.nameLabel,
                  controller: _name,
                  validator: Validators.validateName,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(height: 13.h),
                LabeledTextField(
                  label: AppStrings.ageLabel,
                  controller: _age,
                  validator: Validators.validateAge,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                ),
                SizedBox(height: 13.h),
                LabeledTextField(
                  label: AppStrings.phoneLabel,
                  controller: _phone,
                  validator: Validators.validatePhone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(15),
                  ],
                  onSubmitted: (_) => _save(),
                ),
                SizedBox(height: 21.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _DialogButton(
                      label: AppStrings.cancelLabel,
                      background: AppColors.cancelButtonBg,
                      foreground: AppColors.cancelButtonFg,
                      onPressed: () => Navigator.pop(context),
                    ),
                    SizedBox(width: 8.w),
                    _DialogButton(
                      label: AppStrings.saveLabel,
                      background: AppColors.primaryBlue,
                      foreground: AppColors.white,
                      onPressed: _save,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({required this.photo, required this.onTap});

  final ImageProvider? photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: AppColors.avatarBlue,
      child: Icon(Icons.person, size: 60.sp, color: AppColors.white),
    );

    return Semantics(
      button: true,
      label: 'Add photo',
      child: GestureDetector(
        onTap: onTap,
        child: ClipOval(
          child: SizedBox.square(
            dimension: 80.w,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (photo == null)
                  fallback
                else
                  Image(
                    image: photo!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => fallback,
                  ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    height: 24.h,
                    width: double.infinity,
                    child: ColoredBox(
                      color: AppColors.cameraOverlay,
                      child: Icon(
                        Icons.photo_camera_outlined,
                        size: 19.sp,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        fixedSize: Size(100.w, 30.h),
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        textStyle: TextStyle(
          fontSize: 13.sp,
          letterSpacing: 0,
          fontWeight: FontWeight.w500,
        ),
      ),
      child: Text(label),
    );
  }
}
