import 'package:aspire_tech/features/home/controller/home_controller.dart';
import 'package:aspire_tech/features/home/model/branch.dart';
import 'package:aspire_tech/features/home/model/province.dart';
import 'package:aspire_tech/features/home/view/widgets/branch_details_dialog.dart';
import 'package:aspire_tech/features/home/view/widgets/dropdown_helper.dart';
import 'package:aspire_tech/features/home/view_model/cubit/provinces_cubit.dart';
import 'package:flutter/material.dart';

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

  void showGovernorateDropdown(BuildContext context) {
    final state = provincesCubit.state;
    if (state is! ProvincesSuccess) {
      return;
    }

    homeController.setGovernorateDropdownOpen(true);

    DropdownHelper.showDropdown<Province>(
      context: context,
      key: governorateDropdownKey,
      items: state.provinces,
      selectedItem: homeController.locationData.province,
      getDisplayText: (province) => province.name,
      onItemSelected: (province) {
        homeController.updateProvince(province);
        homeController.setGovernorateDropdownOpen(false);
      },
      onDismiss: () {
        homeController.setGovernorateDropdownOpen(false);
      },
    );
  }

  void showBranchDropdown(BuildContext context) {
    final state = provincesCubit.state;
    if (state is! ProvincesSuccess) {
      return;
    }

    final selectedProvince = homeController.locationData.province;
    if (selectedProvince == null) {
      return;
    }

    homeController.setBranchDropdownOpen(true);

    DropdownHelper.showDropdown<Branch>(
      context: context,
      key: branchDropdownKey,
      items: selectedProvince.branches,
      selectedItem: homeController.locationData.branch,
      getDisplayText: (branch) => branch.name,
      onItemSelected: (branch) {
        // إعادة تعيين branch إلى null لإظهار hint "الفرع" مرة أخرى
        homeController.updateBranch(null);
        // تحديث mainBranch إلى الفرع المختار ليظهر في مكان "الفرع الرئيسي"
        homeController.updateMainBranch(branch);
        homeController.setBranchDropdownOpen(false);
      },
      onDismiss: () {
        homeController.setBranchDropdownOpen(false);
      },
    );
  }

  void showMainBranchDropdown(BuildContext context) {
    final state = provincesCubit.state;
    if (state is! ProvincesSuccess) {
      return;
    }

    // Collect all branches from all provinces for main branch selection
    final allBranches = <Branch>[];
    for (final province in state.provinces) {
      allBranches.addAll(province.branches);
    }

    homeController.setMainBranchDropdownOpen(true);

    DropdownHelper.showDropdown<Branch>(
      context: context,
      key: mainBranchDropdownKey,
      items: allBranches,
      selectedItem: homeController.locationData.mainBranch,
      getDisplayText: (branch) => branch.name,
      icon: Icons.store_outlined,
      onItemSelected: (branch) {
        homeController.updateMainBranch(branch);
        homeController.setMainBranchDropdownOpen(false);
        // Show branch details dialog
        BranchDetailsDialog.show(context, branch);
      },
      onDismiss: () {
        homeController.setMainBranchDropdownOpen(false);
      },
    );
  }
}

