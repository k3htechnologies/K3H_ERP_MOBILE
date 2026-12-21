part of '../procurement_enquiry_screen.dart';

extension _EnquiryComponent on _ProcurementEnquiryScreenState {
  Widget _buildVendorSheet(
    BuildContext sheetContext,
    int materialCount,
    MaterialRequisitionModel overview,
  ) {
    final height = MediaQuery.sizeOf(sheetContext).height * 0.85;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColor.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Vendors for $materialCount material(s)',
                      style: AppTextStyle.ts14SB(color: AppColor.black),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: AppColor.textSecondary),
                    onPressed: () => Navigator.of(sheetContext).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: BlocBuilder<
                  ProcurementEnquiryCubit,
                  ProcurementEnquiryState
                >(
                  bloc: _enquiryCubit,
                  builder: (context, enquiryState) {
                    final vendors = enquiryState.vendorList;
                    final isLoading = enquiryState.isLoading ?? false;
                    return ValueListenableBuilder<Set<String>>(
                      valueListenable: _selectedVendors,
                      builder: (context, selected, _) {
                        final allSelected =
                            vendors.isNotEmpty &&
                            vendors.every(
                              (v) => selected.contains(v.vendorId.toString()),
                            );
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 8),
                            _sectionHeader(
                              title: 'Select Vendor',
                              value: allSelected,
                              selectedCount: selected.length,
                              showCheckbox: vendors.isNotEmpty,
                              onChanged:
                                  (v) => _select(
                                    _selectedVendors,
                                    vendors.map((e) => e.vendorId.toString()),
                                    v == true,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            SearchWidget(
                              hintText:
                                  'Search vendor by name, company or mobile number',
                              textController: _searchC,
                              onSubmit:
                                  (value) => _searchVendors(overview, value),
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child:
                                  isLoading
                                      ? Center(child: loader())
                                      : vendors.isEmpty
                                      ? _centeredNoData(
                                        message:
                                            'No vendors available for selected materials.',
                                      )
                                      : ListView.separated(
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        itemCount: vendors.length,
                                        separatorBuilder:
                                            (_, __) =>
                                                verticalSpacing(height: 12),
                                        itemBuilder: (context, index) {
                                          final v = vendors[index];
                                          return _vendorCard(
                                            v,
                                            selected.contains(
                                              v.vendorId.toString(),
                                            ),
                                          );
                                        },
                                      ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColor.white,
                  border: Border(top: BorderSide(color: AppColor.dividerColor)),
                ),
                child: ValueListenableBuilder<Set<String>>(
                  valueListenable: _selectedVendors,
                  builder: (context, selected, _) {
                    final canSend = materialCount > 0 && selected.isNotEmpty;
                    return CustomButton(
                      onPressed: () {
                        _sendEnquiry(overview: overview, canSend: canSend);
                      },
                      text: 'Send Enquiry',
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _centeredNoData({double iconSize = 120, required String message}) =>
      LayoutBuilder(
        builder:
            (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: noDataWidget(iconSize: iconSize, message: message),
                ),
              ),
            ),
      );
  Widget _chip({
    required String label,
    required Color background,
    required Color foreground,
    Color? borderColor,
    TextStyle? textStyle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(5),
        border: borderColor != null ? Border.all(color: borderColor) : null,
      ),
      child: Text(
        label,
        style:
            textStyle?.copyWith(color: foreground) ??
            AppTextStyle.ts12SB(color: foreground),
      ),
    );
  }

  Widget _sectionHeader({
    required String title,
    required bool value,
    required int selectedCount,
    required ValueChanged<bool?> onChanged,
    bool showCheckbox = true,
    Widget? trailing,
  }) {
    return Row(
      children: [
        if (showCheckbox) ...[
          CustomCheckBox(
            isDisabled: _isEditDisabled,
            isSelected: value,
            onChanged: onChanged,
          ),
          const SizedBox(width: 8),
        ],
        Text(title, style: AppTextStyle.ts14SB(color: AppColor.black)),
        const Spacer(),
        _chip(
          label: '$selectedCount Selected',
          background: AppColor.lightPurpleBg2,
          foreground: AppColor.purple700,
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing],
      ],
    );
  }

  Widget _materialCard(MaterialRequisitionDetailModel item, bool selected) {
    final isDirect = item.materialRequisitionType == 'Direct';
    final category = isDirect ? item.level4Name : item.materialName;
    final name = isDirect ? '' : item.subMaterialName;
    final uom = isDirect ? item.level4SubMaterialUomCode : item.uomCode;
    final qty = '${item.materialQuantity.addCommas()} $uom';
    final id = _idOf(item);
    return InkWell(
      key: ValueKey(item.materialRequisitionDetailId),
      borderRadius: BorderRadius.circular(8),
      onTap:
          _isEditDisabled ? null : () => _onMaterialsToggled([id], !selected),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? AppColor.lightBlueBg2 : AppColor.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColor.lightBlue : AppColor.dividerColor,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 3, color: AppColor.primary),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        spacing: 10,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                CustomCheckBox(
                                  isSelected: selected,
                                  isDisabled: _isEditDisabled,
                                  onChanged:
                                      (v) =>
                                          _onMaterialsToggled([id], v == true),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: _chip(
                                    label: category,
                                    background:
                                        selected
                                            ? AppColor.white.withValues(
                                              alpha: 0.5,
                                            )
                                            : AppColor.lightBlue,
                                    foreground: AppColor.primary,
                                    textStyle: AppTextStyle.ts12SB(
                                      color: AppColor.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _chip(
                            label: qty,
                            background:
                                selected ? AppColor.white : AppColor.lightGrey,
                            foreground: AppColor.black,
                            borderColor: AppColor.dividerColor,
                            textStyle: AppTextStyle.ts10SB(
                              color: AppColor.black,
                            ),
                          ),
                        ],
                      ),
                      if (name.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          name,
                          style: AppTextStyle.ts12M(color: AppColor.black),
                        ),
                      ],
                      buildRowTitleValue(
                        title: "Required Date",
                        fixesWidth: 110,
                        singleLine: false,
                        valueTextStyle: AppTextStyle.ts12M(
                          color: AppColor.black,
                        ),
                        titleTextStyle: AppTextStyle.ts12M(
                          color: AppColor.textSecondary,
                        ),
                        value: formatDateTimeAsDDMMMYYYY(item.requiredDate),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _vendorCard(VendorModel vendor, bool selected) {
    final id = vendor.vendorId.toString();
    final ownershipColor = StatusConfig(
      backgroundColor:
          vendor.ownershipType.toUpperCase() == "OWNER"
              ? AppColor.lightGreen100
              : vendor.ownershipType.toUpperCase() == "PARTNER"
              ? AppColor.lightBlue
              : AppColor.lightGreyBackground,
      textColor:
          vendor.ownershipType.toUpperCase() == "OWNER"
              ? AppColor.darkGreen50
              : vendor.ownershipType.toUpperCase() == "PARTNER"
              ? AppColor.mediumBlue
              : AppColor.grey,
      label: vendor.ownershipType,
    );

    final categoryColor = StatusConfig(
      backgroundColor:
          vendor.vendorBusinessType.toUpperCase() == "DEALER"
              ? AppColor.lightPurpleBg2
              : vendor.vendorBusinessType.toUpperCase() == "MANUFACTURER"
              ? AppColor.lightGreen100
              : AppColor.lightGreyBackground,
      textColor:
          vendor.vendorBusinessType.toUpperCase() == "DEALER"
              ? AppColor.purpleColor
              : vendor.vendorBusinessType.toUpperCase() == "MANUFACTURER"
              ? AppColor.darkGreen50
              : AppColor.grey,
      label: vendor.vendorBusinessType,
    );
    return CustomExpandableCard(
      key: ValueKey(vendor.vendorId),
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color:
              selected
                  ? AppColor.primary.withValues(alpha: 0.5)
                  : AppColor.dividerColor,
        ),
      ),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomCheckBox(
                      isSelected: selected,
                      isDisabled: _isEditDisabled,
                      onChanged:
                          (v) => _select(_selectedVendors, [id], v == true),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        vendor.companyName,
                        style: AppTextStyle.ts14SB(color: AppColor.black),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _chip(
                      label: ownershipColor.label,
                      background: ownershipColor.backgroundColor,
                      foreground: ownershipColor.textColor,
                      textStyle: AppTextStyle.ts12M(
                        color: ownershipColor.textColor,
                      ),
                    ),
                  ],
                ),
              ),
              horizontalSpacing(width: 20),
              _chip(
                label: categoryColor.label,
                background: categoryColor.backgroundColor,
                foreground: categoryColor.textColor,
                textStyle: AppTextStyle.ts12M(color: categoryColor.textColor),
              ),
            ],
          ),
          const SizedBox(height: 6),
          vendorNameTile(companyName: vendor.vendorName),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: AppColor.dividerColor),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildColumnTitleValue(
                title: 'Mobile Number',
                titleTextStyle: AppTextStyle.ts12M(
                  color: AppColor.textSecondary,
                ),
                value: vendor.mobileNumber,
              ),
              buildColumnTitleValue(
                title: 'E-Mail ID',
                titleTextStyle: AppTextStyle.ts12M(
                  color: AppColor.textSecondary,
                ),
                value: vendor.emailId,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: AppColor.dividerColor),
          const SizedBox(height: 10),
          buildColumnTitleValue(
            title: 'GST Number',
            removeExpanded: true,
            titleTextStyle: AppTextStyle.ts12M(color: AppColor.textSecondary),
            value: vendor.gstNumber,
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: AppColor.dividerColor),
          const SizedBox(height: 10),
          buildColumnTitleValue(
            title: 'Address',
            removeExpanded: true,
            titleTextStyle: AppTextStyle.ts12M(color: AppColor.textSecondary),
            value: vendor.address,
          ),
        ],
      ),
    );
  }
}
