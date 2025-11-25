import 'package:aspire_tech/core/utils/app_colors/app_color.dart';
import 'package:flutter/material.dart';

class LoadingProgressComponant extends StatelessWidget {
  const LoadingProgressComponant({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator.adaptive(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
      ),
    );
  }
}
