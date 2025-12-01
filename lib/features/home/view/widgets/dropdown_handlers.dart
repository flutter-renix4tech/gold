import 'package:aspire_tech/features/home/controller/home_controller.dart';
import 'package:aspire_tech/features/home/model/branch.dart';
import 'package:aspire_tech/features/home/model/province.dart';
import 'package:aspire_tech/features/home/view/widgets/dropdown_helper.dart';
import 'package:aspire_tech/features/home/view_model/cubit/provinces_cubit.dart';
import 'package:flutter/material.dart';

/// Handles dropdown interactions for governorate and branch selection
class DropdownHandlers {
  final HomeController homeController;
  final ProvincesCubit provincesCubit;
  final GlobalKey governorateDropdownKey;
  final GlobalKey branchDropdownKey;
  final GlobalKey mainBranchDropdownKey;

  DropdownHandlers({
    required this.homeController,
    required this.provincesCubit,
    required this.governorateDropdownKey,
    required this.branchDropdownKey,
    required this.mainBranchDropdownKey,
  });

  /// Show governorate dropdown menu
  void showGovernorateDropdown(BuildContext context) {
    final state = provincesCubit.state;
    if (state is! ProvincesSuccess) return;

    homeController.setGovernorateDropdownOpen(true);

    DropdownHelper.showDropdown<Province>(
      context: context,
      key: governorateDropdownKey,
      items: state.provinces,
      selectedItem: homeController.locationData.province,
      getDisplayText: (province) => province.name,
      onItemSelected: (province) {
        homeController.updateProvince(province);
        // Auto-select first branch if available
        if (province.branches.isNotEmpty) {
          homeController.updateBranch(province.branches.first);
          homeController.updateMainBranch(province.branches.first);
        }
      },
      onDismiss: () {
        homeController.setGovernorateDropdownOpen(false);
      },
    );
  }

  /// Show branch dropdown menu
  void showBranchDropdown(BuildContext context) {
    final province = homeController.locationData.province;
    if (province == null || province.branches.isEmpty) return;

    homeController.setBranchDropdownOpen(true);

    DropdownHelper.showDropdown<Branch>(
      context: context,
      key: branchDropdownKey,
      items: province.branches,
      selectedItem: homeController.locationData.branch,
      getDisplayText: (branch) => branch.name,
      onItemSelected: (branch) {
        homeController.updateBranch(branch);
        homeController.updateMainBranch(branch);
      },
      onDismiss: () {
        homeController.setBranchDropdownOpen(false);
      },
    );
  }
}
