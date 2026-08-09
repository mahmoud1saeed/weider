import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:weider/core/constants/language_enum.dart';
import 'package:weider/core/constants/typedefs/type_defs.dart';
import 'package:weider/core/extension/locale_on_context.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/theme/app_colors.dart';

class CustomTextInputField extends StatefulWidget {
  const CustomTextInputField({
    super.key,
    this.controller,
    required this.label,
    required this.hint,
    this.isDate = false,
    this.onTap,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.onCompleteWriting,
    this.isModify = true,
    this.maxLines,
    this.isSearch = false,
    this.borderRadius = const BorderRadius.all(Radius.circular(4.0)),
    this.fillColor = AppColors.surface,
    this.onSaved, 
  });
  final TextEditingController? controller;
  final String label;
  final String hint;
  final bool isDate;
  final bool isSearch;
  final bool isModify;
  final ValueChanged<String>? onChanged;
  final OnSaved? onSaved;
  final TextInputType? keyboardType;
  final void Function()? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final void Function()? onCompleteWriting;
  final int? maxLines;
  final BorderRadius borderRadius;
  final Color fillColor;

  @override
  State<CustomTextInputField> createState() => _CustomTextInputFieldState();
}

class _CustomTextInputFieldState extends State<CustomTextInputField> {
  late bool readOnly;
  late bool modifiedComplete = false;
  bool autofocus = false;
  // late FocusNode _focusNode;
  @override
  void initState() {
    super.initState();
    readOnly = widget.isDate || !widget.isModify;
    // _focusNode = FocusNode();
  }

  @override
  void dispose() {
    // _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      onEditingComplete: widget.onCompleteWriting,
      textDirection: context.langCode == AppLanguage.ar
          ? TextDirection.rtl
          : TextDirection.ltr,
      maxLines: widget.maxLines,
      textAlign: context.langCode == AppLanguage.ar
          ? TextAlign.right
          : TextAlign.left,
      // minLines: 1,
      
      controller: widget.controller,
      style: TextStyle(color: AppColors.white),
      onTap: widget.isDate ? widget.onTap : null,
      keyboardType: widget.keyboardType,
      cursorColor: AppColors.primary,
      autofocus: autofocus,
      // focusNode: _focusNode,
      readOnly: readOnly,
      validator: widget.validator,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSaved: widget.onSaved,
      decoration: InputDecoration(
        labelText: widget.label,
        
        hintText: widget.hint,
        // isDense: true,
        contentPadding: EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: widget.borderRadius,
          borderSide: BorderSide(color: AppColors.gray, width: .25),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: widget.borderRadius,

          borderSide: BorderSide(color: AppColors.gray, width: .25),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: widget.borderRadius,

          borderSide: BorderSide(color: AppColors.primary, width: .25),
        ),
        // contentPadding: EdgeInsets.fromLTRB(8, 2, 8, 2),
        hintStyle: context.med14.copyWith(color: AppColors.gray),
        hintTextDirection: context.langCode == AppLanguage.ar
            ? TextDirection.rtl
            : TextDirection.ltr,

        labelStyle: context.semiB16.copyWith(color: AppColors.primaryLighter),
        suffixIcon: context.langCode == AppLanguage.ar ? null : _buildIcon(),
        prefixIcon: context.langCode == AppLanguage.ar ? _buildIcon() : null,
        filled: true,
        fillColor: widget.fillColor,
      ),
    );
  }

  Widget? _buildIcon() {
    if (widget.isDate) {
      return Icon(
        Icons.calendar_month_outlined,
        color: AppColors.primaryLighter,
      );
    }

    if (!widget.isModify) {
      return readOnly
          ? IconButton(
              onPressed: () {
                setState(() {
                  readOnly = false;
                });
                // Future.delayed(Duration(milliseconds: 100), () {
                //   _focusNode.requestFocus();
                // });
              },
              icon: Icon(Icons.edit_outlined, color: AppColors.primaryLighter),
            )
          : IconButton(
              onPressed: () {
                setState(() {
                  readOnly = true;
                });

                // _focusNode.unfocus();
              },
              icon: Icon(Icons.check, color: AppColors.primary),
            );
    }
    if (widget.isSearch) {
      return Icon(Icons.search, color: AppColors.primaryLighter, size: 24);
    }
    return null;
  }
}
