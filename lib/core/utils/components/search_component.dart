import 'package:aspire_tech/core/utils/app_strings/app_strings.dart';
import 'package:aspire_tech/core/utils/components/form_field_componant.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SearchComponent extends StatelessWidget {
  const SearchComponent({
    super.key,
    required this.controller,
    this.hintText,
    this.onChange,
  });

  final TextEditingController controller;
  final String? hintText;
  final void Function(String)? onChange;

  @override
  Widget build(BuildContext context) {
    return TextFieldComponent(
      controller: controller,
      borderRadius: 10.r,
      hintText: hintText ?? AppStrings.search.tr(),
      suffixIcon: Icons.search,
      onChange: onChange,
    );
  }
}
