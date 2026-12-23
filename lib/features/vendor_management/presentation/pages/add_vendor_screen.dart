// ignore_for_file: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/country_code.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/masters/procurement_master/sub_material_master/data/model/sub_material_master.model.dart';
import 'package:k3h_erp_app/features/masters/specification_and_budget/specification_master/data/model/specification_master.model.dart';
import 'package:k3h_erp_app/features/vendor_management/data/model/vendor.model.dart';
import 'package:k3h_erp_app/features/vendor_management/presentation/cubit/vendor/vendor_cubit.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/input_validator.dart';
import 'package:k3h_erp_app/utils/static/static_dropdown_data.dart';
import 'package:k3h_erp_app/widgets/address/address_widget.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/app_bar/search_widget.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/checkbox/custom_checkbox.dart';
import 'package:k3h_erp_app/widgets/chip_style_tab_bar.dart';
import 'package:k3h_erp_app/widgets/custom_multi_file_picker.dart';
import 'package:k3h_erp_app/widgets/dropdown/custom_dropdown.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class AddVendorScreen extends StatefulWidget {
  final VendorModel? vendor;
  final int? index;
  const AddVendorScreen({super.key, required this.vendor, this.index});
  @override
  State<AddVendorScreen> createState() => _AddVendorScreenState();
}

class _AddVendorScreenState extends State<AddVendorScreen>
    with SingleTickerProviderStateMixin {
  late VendorCubit _vendorCubit;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameC,
      companyNameC,
      mobileC,
      emailC,
      aadhaarC,
      panC,
      gstC,
      addressC,
      searchC,
      contractSearchC;
  final ValueNotifier<Map<String, dynamic>?> selectedVendorType = ValueNotifier(
    null,
  );
  final ValueNotifier<Map<String, dynamic>?> selectedOwnershipType =
      ValueNotifier(null);
  final ValueNotifier<Map<String, dynamic>?> selectedVendorBusinessType =
      ValueNotifier(null);
  final ValueNotifier<Map<String, dynamic>?> selectedCompanyType =
      ValueNotifier(null);
  MultiFilePickerModel aadhaarCard = MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );
  MultiFilePickerModel panCard = MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );
  MultiFilePickerModel gstCertificate = MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );
  int countryMasterId = 1;
  int stateMasterId = -1;
  int districtMasterId = -1;
  int cityMasterId = -1;
  final ValueNotifier<Map<String, dynamic>?> _selectedGstCode = ValueNotifier(
    null,
  );
  late final TabController _tabController;

  // Source + filtered lists
  List<SubMaterialMasterModel> allSubMaterialList = [];
  final ValueNotifier<List<SubMaterialMasterModel>> filteredMaterialList =
      ValueNotifier([]);
  final ValueNotifier<List<SpecificationMasterModel>> contractList =
      ValueNotifier([]);
  final ValueNotifier<List<SpecificationMasterModel>> filteredContractList =
      ValueNotifier([]);

  final ValueNotifier<List<SubMaterialMasterModel>> selectedMaterials =
      ValueNotifier([]);
  final ValueNotifier<List<SpecificationMasterModel>> selectedContracts =
      ValueNotifier([]);

  ValueNotifier<CountryCode> selectedMobileNoCountry = ValueNotifier(
    countryList.firstWhere((e) => e.code == "+91"),
  );
  final ValueNotifier<bool> _isMobileNumberAlreadyExist = ValueNotifier(false);
  bool get _isEditMode => widget.vendor != null;
  @override
  void initState() {
    super.initState();
    _vendorCubit = context.read<VendorCubit>();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabChange);

    initializeTextEditingControllers();
    getMaterialList();
    if (_isEditMode) {
      _populateFormFields(widget.vendor!);
    }
  }

  @override
  void dispose() {
    super.dispose();
    disposeControllers();
    filteredMaterialList.dispose();
    filteredContractList.dispose();
    contractList.dispose();
    selectedMaterials.dispose();
    selectedContracts.dispose();
    _tabController.dispose();
  }

  void disposeControllers() {
    nameC.dispose();
    mobileC.dispose();
    emailC.dispose();
    aadhaarC.dispose();
    panC.dispose();
    gstC.dispose();
    addressC.dispose();
    companyNameC.dispose();
    searchC.dispose();
    contractSearchC.dispose();
  }

  void initializeTextEditingControllers() {
    nameC = TextEditingController();
    companyNameC = TextEditingController();
    mobileC = TextEditingController();
    emailC = TextEditingController();
    aadhaarC = TextEditingController();
    panC = TextEditingController();
    gstC = TextEditingController();
    addressC = TextEditingController();
    searchC = TextEditingController();
    contractSearchC = TextEditingController();
  }

  void _handleTabChange() {
    if (!_tabController.indexIsChanging) {
      if (_tabController.index == 0) {
        searchC.clear();
      } else {
        contractSearchC.clear();
        getContractList();
      }
    }
  }

  Future<void> getMaterialList() async {
    allSubMaterialList = await _vendorCubit.getMaterialSubMaterialUOMMaster(
      context,
    );
    filteredMaterialList.value = List.from(allSubMaterialList);
    _vendorCubit.closeLoader();
  }

  Future<void> getContractList() async {
    contractList.value = await _vendorCubit.getSpecificationMasterList(context);
    filteredContractList.value = List.from(contractList.value);
    _vendorCubit.closeLoader();
  }

  Future _populateFormFields(VendorModel vendor) async {
    nameC.text = vendor.vendorName;
    companyNameC.text = vendor.companyName;
    mobileC.text = vendor.mobileNumber;
    emailC.text = vendor.emailId;
    aadhaarC.text = vendor.aadharCardNumber;
    panC.text = vendor.panCardNumber;
    gstC.text = vendor.gstNumber;
    addressC.text = vendor.address;
    countryMasterId = vendor.countryMasterId;
    stateMasterId = vendor.stateMasterId;
    _selectedGstCode.value = getGstStateCodeFromStorage(stateMasterId);
    districtMasterId = vendor.districtMasterId;
    cityMasterId = vendor.cityMasterId;
    selectedCompanyType.value = firmTypeList.firstWhere(
      (element) => element['DisplayName'] == vendor.companyType,
      orElse: () => firmTypeList.first,
    );
    selectedVendorType.value = vendorTypeList.firstWhere(
      (element) => element['DisplayName'] == vendor.vendorType,
      orElse: () => vendorTypeList.first,
    );
    if (vendor.mobileNumberCountryCode.isNotEmpty) {
      selectedMobileNoCountry.value = countryList.firstWhere(
        (e) => e.code == vendor.mobileNumberCountryCode,
        orElse:
            () => CountryCode(
              name: "India",
              code: "+91",
              countryCode: "IN",
              mobileLength: 10,
              regex: RegExp(r'^[6-9]\d{9}$'),
            ),
      );
    }
    aadhaarCard.fileNameList =
        vendor.aadharCardUrl == "" ? [] : vendor.aadharCardUrl.split(",");
    aadhaarCard.fileBytesList = List.generate(
      aadhaarCard.fileNameList.length,
      (_) => Uint8List(0),
    );
    panCard.fileNameList =
        vendor.panCardUrl == "" ? [] : vendor.panCardUrl.split(",");
    panCard.fileBytesList = List.generate(
      panCard.fileNameList.length,
      (_) => Uint8List(0),
    );
    gstCertificate.fileNameList =
        vendor.gstCertificateUrl == ""
            ? []
            : vendor.gstCertificateUrl.split(",");
    gstCertificate.fileBytesList = List.generate(
      gstCertificate.fileNameList.length,
      (_) => Uint8List(0),
    );
    selectedMaterials.value = List.from(vendor.submaterialList);
    selectedContracts.value = List.from(vendor.specificationMasterData);
    selectedOwnershipType.value = ownershipTypeList.firstWhere(
      (element) => element['DisplayName'] == vendor.ownershipType,
      orElse: () => ownershipTypeList.first,
    );
    selectedVendorBusinessType.value = vendorBusinessTypeList.firstWhere(
      (element) => element['DisplayName'] == vendor.vendorBusinessType,
      orElse: () => vendorBusinessTypeList.first,
    );
  }

  /// GENERIC SEARCH: FILTER [source] INTO [target] USING [match].
  void _search<T>(
    TextEditingController controller,
    List<T> source,
    ValueNotifier<List<T>> target,
    bool Function(T item, String query) match,
  ) {
    final query = controller.text.trim().toLowerCase();
    target.value =
        query.isEmpty
            ? List.from(source)
            : source.where((item) => match(item, query)).toList();
  }

  void _searchMaterialList() => _search<SubMaterialMasterModel>(
    searchC,
    allSubMaterialList,
    filteredMaterialList,
    (item, q) => item.materialName.toLowerCase().contains(q),
  );

  void _searchContractList() => _search<SpecificationMasterModel>(
    contractSearchC,
    contractList.value,
    filteredContractList,
    (item, q) => item.categoryName.toLowerCase().contains(q),
  );

  /// GENERIC TOGGLE: ADDS [item] TO [selected] IF ABSENT, REMOVES IT IF PRESENT.
  void _toggle<T>(ValueNotifier<List<T>> selected, T item, int Function(T) id) {
    final list = [...selected.value];
    final i = list.indexWhere((e) => id(e) == id(item));
    if (i >= 0) {
      list.removeAt(i);
    } else {
      list.add(item);
    }
    selected.value = list;
  }

  void _toggleSelectAllMaterials(bool allSelected) {
    final visible = filteredMaterialList.value;
    final visibleIds = visible.map((e) => e.subMaterialMasterId).toSet();

    final others =
        selectedMaterials.value
            .where((e) => !visibleIds.contains(e.subMaterialMasterId))
            .toList();

    selectedMaterials.value = allSelected ? others : [...others, ...visible];
  }

  void _toggleMaterialSelection(SubMaterialMasterModel item) =>
      _toggle(selectedMaterials, item, (e) => e.subMaterialMasterId);

  void _toggleContractSelection(SpecificationMasterModel item) =>
      _toggle(selectedContracts, item, (e) => e.specificationMasterId);

  String get _subMaterialIds =>
      selectedMaterials.value.map((e) => e.subMaterialMasterId).join(',');

  String get _contractIds =>
      selectedContracts.value.map((e) => e.specificationMasterId).join(',');
  void _saveForm() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final selectedVendorTypeValue = selectedVendorType.value?['DisplayName'];
    switch (selectedVendorTypeValue) {
      case "Material":
        if (selectedMaterials.value.isEmpty) {
          showErrorMessage(
            context,
            'Error',
            "Please select at least one material.",
          );
          return;
        }
      case "Contractor":
        if (selectedContracts.value.isEmpty) {
          showErrorMessage(
            context,
            'Error',
            "Please select at least one contract.",
          );
          return;
        }
      case "Both":
        if (selectedMaterials.value.isEmpty ||
            selectedContracts.value.isEmpty) {
          showErrorMessage(
            context,
            'Error',
            "Please select at least one material and one contract.",
          );
          return;
        }
      default:
        showErrorMessage(
          context,
          'Error',
          "Please select a valid Vendor Type.",
        );
    }
    if (selectedMaterials.value.isEmpty) {
      showErrorMessage(
        context,
        'Error',
        "Please select at least one material.",
      );
      return;
    }

    if (widget.vendor == null) {
      _vendorCubit.addVendor(
        context: context,
        companyName: companyNameC.value.text,
        companyType: selectedCompanyType.value?["DisplayName"],
        ownershipType: selectedOwnershipType.value?["DisplayName"],
        vendorBusinessType: selectedVendorBusinessType.value?["DisplayName"],
        vendorName: nameC.value.text,
        mobileNumber: mobileC.value.text,
        emailId: emailC.value.text,
        aadharCardNumber: aadhaarC.value.text,
        panCardNumber: panC.value.text,
        gstNumber: gstC.value.text,
        address: addressC.value.text,
        countryMasterId: countryMasterId.toString(),
        stateMasterId: stateMasterId.toString(),
        districtMasterId: districtMasterId.toString(),
        cityMasterId: cityMasterId.toString(),
        subMaterialIds: _subMaterialIds,
        contractIds: _contractIds,
        aadharCard: aadhaarCard,
        panCard: panCard,
        gstCertificate: gstCertificate,
        vendorType: selectedVendorType.value?['DisplayName'],
        mobileNumberCountryCode: selectedMobileNoCountry.value.code,
      );
    } else {
      _vendorCubit.updateVendor(
        index: widget.index ?? 0,
        vendorId: widget.vendor!.vendorId,
        uniquekey: widget.vendor!.uniquekey,
        context: context,
        companyName: companyNameC.value.text,
        companyType: selectedCompanyType.value?["DisplayName"],
        ownershipType: selectedOwnershipType.value?["DisplayName"],
        vendorBusinessType: selectedVendorBusinessType.value?["DisplayName"],
        vendorName: nameC.value.text,
        vendorType: selectedVendorType.value?['DisplayName'],
        mobileNumberCountryCode: selectedMobileNoCountry.value.code,
        mobileNumber: mobileC.value.text,
        emailId: emailC.value.text,
        aadharCardNumber: aadhaarC.value.text,
        panCardNumber: panC.value.text,
        gstNumber: gstC.value.text,
        address: addressC.value.text,
        countryMasterId: countryMasterId.toString(),
        stateMasterId: stateMasterId.toString(),
        districtMasterId: districtMasterId.toString(),
        cityMasterId: cityMasterId.toString(),
        subMaterialIds: _subMaterialIds,
        contractIds: _contractIds,
        aadharCard: aadhaarCard,
        panCard: panCard,
        gstCertificate: gstCertificate,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Vendor Management",
        authorization: AuthorizationModel(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Form(
            key: _formKey,
            child: Column(
              spacing: 16,
              children: [
                _card("Basic Details", [
                  ValueListenableBuilder(
                    valueListenable: selectedVendorType,
                    builder: (context, selectedVendorT, child) {
                      return CustomDropDownWidget(
                        key: ValueKey(
                          'type_${selectedVendorT?['zAttributesId'] ?? ""}',
                        ),
                        title: "Vendor Type",
                        hintText: "Select Vendor Type",
                        initialValue: selectedVendorT,
                        isRequired: true,
                        dataList: vendorTypeList,
                        onSelected: (value) {
                          selectedVendorType.value = value;
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Vendor Type is required.';
                          }
                          return null;
                        },
                        onValueClear: () {
                          selectedVendorType.value = null;
                        },
                      );
                    },
                  ),
                  CustomTextField(
                    inputFormatterList: InputValidator.textOnly(50),
                    textController: nameC,
                    title: "Vendor Name",
                    isRequired: true,
                    hint: "Enter Vendor Name",
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Vendor Name is required.";
                      }
                      return null;
                    },
                  ),
                  CustomTextField(
                    title: "Company Name",
                    hint: "Enter Company Name",
                    inputFormatterList: InputValidator.textDigit(50),
                    isRequired: true,
                    textController: companyNameC,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Company Name is required.";
                      }
                      return null;
                    },
                  ),
                  ValueListenableBuilder(
                    valueListenable: selectedMobileNoCountry,
                    builder: (context, value, child) {
                      return CustomTextField(
                        title: 'Mobile Number',
                        hint: "Enter Mobile Number",
                        isRequired: true,
                        textController: mobileC,
                        showCountryDropdown: true,
                        readOnly: _isEditMode,
                        keyboardType: TextInputType.number,
                        selectedCountry: value,
                        onCountryChanged: (country) {
                          if (country == null) return;
                          selectedMobileNoCountry.value = country;
                        },
                        inputFormatterList: [
                          LengthLimitingTextInputFormatter(value.mobileLength),
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          final mobile = value?.trim() ?? "";
                          final country = selectedMobileNoCountry.value;
                          if (value == null || value.isEmpty) {
                            return "Mobile Number is required.";
                          }
                          if (mobile.isNotEmpty) {
                            if ((mobile.length != country.mobileLength) ||
                                country.regex != null &&
                                    !country.regex!.hasMatch(mobile)) {
                              return "Invalid Mobile Number";
                            }
                            if (_isMobileNumberAlreadyExist.value) {
                              return "Mobile number already exists";
                            }
                          }
                          return null;
                        },
                        onChangeFunction: (value) async {
                          final country = selectedMobileNoCountry.value;
                          if (value.isNotEmpty &&
                              country.mobileLength == value.length) {
                            _isMobileNumberAlreadyExist.value =
                                (await _vendorCubit.fetchVendorByMobile(
                                  value,
                                )).isNotEmpty;
                          } else {
                            _isMobileNumberAlreadyExist.value = false;
                          }
                        },
                      );
                    },
                  ),
                  CustomTextField(
                    textController: emailC,
                    title: "E-mail ID",
                    hint: "Enter E-Mail ID",
                    isRequired: true,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "E-Mail ID is required.";
                      }
                      if (!InputValidator.isValidEmail(value)) {
                        return "Enter a Valid E-Mail ID";
                      }
                      return null;
                    },
                  ),
                  ValueListenableBuilder(
                    valueListenable: selectedCompanyType,
                    builder: (context, value, child) {
                      return CustomDropDownWidget(
                        title: "Company Type",
                        hintText: "Select Company Type",
                        initialValue: selectedCompanyType.value,
                        isRequired: true,
                        dataList: firmTypeList,
                        onSelected: (value) {
                          selectedCompanyType.value = value;
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Company Type is required.';
                          }
                          return null;
                        },
                        onValueClear: () {
                          selectedCompanyType.value = null;
                        },
                      );
                    },
                  ),
                  ValueListenableBuilder(
                    valueListenable: selectedOwnershipType,
                    builder: (context, selectedOwnerT, child) {
                      return CustomDropDownWidget(
                        key: ValueKey(
                          'type_${selectedOwnerT?['zAttributesId'] ?? ""}',
                        ),
                        title: "Ownership Type",
                        hintText: "Select Ownership Type",
                        initialValue: selectedOwnerT,
                        isRequired: true,
                        dataList: ownershipTypeList,
                        onSelected: (value) {
                          selectedOwnershipType.value = value;
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Ownership Type is required.';
                          }
                          return null;
                        },
                        onValueClear: () {
                          selectedOwnershipType.value = null;
                        },
                      );
                    },
                  ),
                  ValueListenableBuilder(
                    valueListenable: selectedVendorBusinessType,
                    builder: (context, selectedVendorBusinessT, child) {
                      return CustomDropDownWidget(
                        key: ValueKey(
                          'type_${selectedVendorBusinessT?['zAttributesId'] ?? ""}',
                        ),
                        title: "Business Type",
                        hintText: "Select Business Type",
                        initialValue: selectedVendorBusinessT,
                        isRequired: true,
                        dataList: vendorBusinessTypeList,
                        onSelected: (value) {
                          selectedVendorBusinessType.value = value;
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Business Type is required.';
                          }
                          return null;
                        },
                        onValueClear: () {
                          selectedVendorBusinessType.value = null;
                        },
                      );
                    },
                  ),
                ]),
                _card("Address Details", [
                  CustomTextField(
                    textController: addressC,
                    title: "Address",
                    hint: "Enter Address",
                    minLines: 3,
                    maxLines: 3,
                    isRequired: true,
                    inputFormatterList: [LengthLimitingTextInputFormatter(500)],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Address is required.";
                      }
                      if (value.length < 25) {
                        return "Address must be at least 25 characters long.";
                      }
                      return null;
                    },
                  ),
                  AddressWidget(
                    formKey: _formKey,
                    incomingCountryId: widget.vendor?.countryMasterId ?? 1,
                    incomingStateId: widget.vendor?.stateMasterId,
                    incomingDistrictId: widget.vendor?.districtMasterId,
                    incomingCityId: widget.vendor?.cityMasterId,
                    countryChange: (selectedCountry) {
                      countryMasterId = selectedCountry['zAttributesId'];
                    },
                    stateChange: (selectedState) {
                      final id = selectedState['zAttributesId'] as int? ?? -1;
                      stateMasterId = id;

                      if (id == -1) {
                        _selectedGstCode.value = null;
                        gstC.clear();
                      } else {
                        _selectedGstCode.value = getGstStateCodeFromStorage(id);
                        gstC.text = _selectedGstCode.value?['gstStateCode'];
                      }
                    },
                    districtChange: (selectedDistrict) {
                      districtMasterId = selectedDistrict['zAttributesId'];
                    },
                    cityChange: (selectedCity) {
                      cityMasterId = selectedCity['zAttributesId'];
                    },
                  ),
                ]),
                _card("Government Identifiers", [
                  CustomTextField(
                    inputFormatterList: InputValidator.panInputFormatters(),
                    textController: panC,
                    title: "PAN Card Number",
                    hint: "Enter PAN Card Number",
                    isRequired: true,
                    validator: (value) {
                      if ((value == null || value.trim().isEmpty)) {
                        return "PAN Number is required.";
                      }
                      if (value.trim().isNotEmpty &&
                          !InputValidator.isValidPAN(value)) {
                        return "Invalid PAN Number";
                      }
                      return null;
                    },
                  ),
                  CustomMultiFilePicker(
                    maxFiles: 3,
                    initialFileList: panCard.fileNameList,
                    title: "PAN Card",
                    filePickType: FilePickType.kycDocument,
                    isRequired: true,
                    onFilePickedCallback: (bytesList, filesList) {
                      panCard.fileBytesList = bytesList;
                      panCard.fileNameList = filesList;
                    },
                    validator: (file) {
                      if (file == null || file.isEmpty) {
                        return "Pan Card file required.";
                      }
                      return null;
                    },
                    onFileDeleteCallback: (
                      fileBytesList,
                      fileNameList,
                      deletedFiles,
                    ) {
                      panCard.fileBytesList = fileBytesList;
                      panCard.fileNameList = fileNameList;
                      panCard.deletedFileList = deletedFiles;
                    },
                  ),
                  ValueListenableBuilder<Map<String, dynamic>?>(
                    valueListenable: _selectedGstCode,
                    builder: (context, gstData, child) {
                      final stateName =
                          gstData?['DisplayName']?.toString() ?? '';
                      final gstCode =
                          gstData?['gstStateCode']?.toString() ?? '';
                      return CustomTextField(
                        inputFormatterList: InputValidator.gstInputFormatters(),
                        textController: gstC,
                        title:
                            stateName.isNotEmpty && gstCode.isNotEmpty
                                ? "GST Number ($stateName GST Code - $gstCode)"
                                : "GST Number",
                        hint: "Enter GST Number",
                        isRequired: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'GST number is required.';
                          }
                          if (!InputValidator.isValidGST(
                            value,
                            gstStateCode: gstCode,
                          )) {
                            return gstCode.isNotEmpty
                                ? "Enter a valid GST Number for selected state ($stateName GST Code - $gstCode)."
                                : "Enter a valid GST number";
                          }
                          return null;
                        },
                      );
                    },
                  ),
                  CustomMultiFilePicker(
                    maxFiles: 3,
                    initialFileList: gstCertificate.fileNameList,
                    filePickType: FilePickType.kycDocument,
                    title: "GST Certificate",
                    isRequired: true,
                    onFilePickedCallback: (fileByteList, fileNameList) {
                      gstCertificate.fileBytesList = fileByteList;
                      gstCertificate.fileNameList = fileNameList;
                    },
                    onFileDeleteCallback: (
                      fileBytesList,
                      fileNameList,
                      deletedUrl,
                    ) {
                      gstCertificate.fileBytesList = fileBytesList;
                      gstCertificate.fileNameList = fileNameList;
                      gstCertificate.deletedFileList = deletedUrl;
                    },
                    validator: (file) {
                      if (file == null || file.isEmpty) {
                        return "GST Certificate file required.";
                      }
                      return null;
                    },
                  ),
                  CustomTextField(
                    inputFormatterList:
                        InputValidator.aadhaarNumberInputFormatter(),
                    textController: aadhaarC,
                    title: "Aadhaar Card Number",
                    hint: "Enter Aadhaar Card Number",
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if ((value ?? '').trim().isNotEmpty &&
                          !InputValidator.isValidAadharNumber(value!)) {
                        return "Invalid Aadhaar Card Number";
                      }
                      return null;
                    },
                  ),
                  CustomMultiFilePicker(
                    maxFiles: 3,
                    initialFileList: aadhaarCard.fileNameList,
                    filePickType: FilePickType.kycDocument,
                    title: "Aadhaar Card",
                    onFilePickedCallback: (bytesList, fileList) {
                      aadhaarCard.fileBytesList = bytesList;
                      aadhaarCard.fileNameList = fileList;
                    },
                    onFileDeleteCallback: (
                      fileBytesList,
                      fileNamelist,
                      deletedFiles,
                    ) {
                      aadhaarCard.fileBytesList = fileBytesList;
                      aadhaarCard.fileNameList = fileNamelist;
                      aadhaarCard.deletedFileList = deletedFiles;
                    },
                  ),
                ]),
                _card('Material and Contract Management', [
                  ChipStyleTabBar(
                    controller: _tabController,
                    tabs: ['Material', 'Contract'],
                    style: ChipTabBarStyle.underline,
                  ),
                  verticalSpacing(),
                  SizedBox(
                    height: 400,
                    child: TabBarView(
                      controller: _tabController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildMaterialTabContent(),
                        _buildContractTabContent(),
                      ],
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 70,
          padding: EdgeInsets.all(16),
          child: CustomButton(
            leading: Icon(
              widget.vendor != null ? Icons.edit : Icons.add,
              color: AppColor.white,
              size: 18,
            ),
            text: _isEditMode ? 'Update' : 'Add',
            onPressed: _saveForm,
            backgroundColor: AppColor.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildMaterialTabContent() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        spacing: 10,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchWidget(
            textController: searchC,
            hintText: "Search By Material Name",
            onSubmit: (v) {
              _searchMaterialList();
            },
          ),
          ValueListenableBuilder<List<SubMaterialMasterModel>>(
            valueListenable: filteredMaterialList,
            builder: (context, list, _) {
              return ValueListenableBuilder<List<SubMaterialMasterModel>>(
                valueListenable: selectedMaterials,
                builder: (context, selectedList, _) {
                  final selectedIds =
                      selectedList.map((e) => e.subMaterialMasterId).toSet();
                  final allSelected =
                      list.isNotEmpty &&
                      list.every(
                        (e) => selectedIds.contains(e.subMaterialMasterId),
                      );

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _toggleSelectAllMaterials(allSelected),
                        child: AbsorbPointer(
                          child: CustomCheckBox(
                            key: ValueKey(allSelected),
                            isSelected: allSelected,
                            title: '${allSelected ? "Deselect" : "Select"} All',
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.lightBlue,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          "Selected: ${selectedList.length}",
                          style: AppTextStyle.ts12SB(color: AppColor.primary),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
          Expanded(
            child: BlocBuilder<VendorCubit, VendorState>(
              builder: (context, state) {
                return ValueListenableBuilder<List<SubMaterialMasterModel>>(
                  valueListenable: filteredMaterialList,
                  builder: (context, list, child) {
                    if (state.isLoading ?? false) {
                      return Center(child: CircularProgressIndicator());
                    }
                    if (list.isEmpty) {
                      return Center(
                        child: noDataWidget(
                          message: 'No data found',
                          iconSize: 120,
                        ),
                      );
                    }
                    return ValueListenableBuilder<List<SubMaterialMasterModel>>(
                      valueListenable: selectedMaterials,
                      builder: (context, selectedList, _) {
                        final selectedIds =
                            selectedList
                                .map((e) => e.subMaterialMasterId)
                                .toSet();
                        return ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: list.length,
                          separatorBuilder:
                              (_, __) => verticalSpacing(height: 8),
                          itemBuilder: (context, index) {
                            final item = list[index];
                            final isSelected = selectedIds.contains(
                              item.subMaterialMasterId,
                            );
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.subMaterialName,
                                          style: AppTextStyle.ts14M(
                                            color: AppColor.black,
                                          ),
                                        ),
                                        Text(
                                          item.materialName,
                                          style: AppTextStyle.ts14R(
                                            color: AppColor.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  isSelected
                                      ? CustomIconButton.delete(
                                        onPressed:
                                            () =>
                                                _toggleMaterialSelection(item),
                                      )
                                      : CustomIconButton.add(
                                        onPressed:
                                            () =>
                                                _toggleMaterialSelection(item),
                                      ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContractTabContent() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchWidget(
            hintText: "Search By Category Name",
            textController: contractSearchC,
            onSubmit: (value) {
              _searchContractList();
            },
          ),
          verticalSpacing(),
          Expanded(
            child: BlocBuilder<VendorCubit, VendorState>(
              builder: (context, state) {
                return ValueListenableBuilder<List<SpecificationMasterModel>>(
                  valueListenable: filteredContractList,
                  builder: (context, list, child) {
                    if (state.isLoading ?? false) {
                      return Center(child: CircularProgressIndicator());
                    }
                    if (list.isEmpty) {
                      return Center(
                        child: noDataWidget(
                          message: 'No data found',
                          iconSize: 120,
                        ),
                      );
                    }
                    return ValueListenableBuilder<
                      List<SpecificationMasterModel>
                    >(
                      valueListenable: selectedContracts,
                      builder: (context, selectedList, _) {
                        final selectedIds =
                            selectedList
                                .map((e) => e.specificationMasterId)
                                .toSet();
                        return ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: list.length,
                          separatorBuilder:
                              (_, __) => verticalSpacing(height: 8),
                          itemBuilder: (context, index) {
                            final item = list[index];
                            final isSelected = selectedIds.contains(
                              item.specificationMasterId,
                            );
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.categoryName,
                                          style: AppTextStyle.ts14M(
                                            color: AppColor.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  isSelected
                                      ? CustomIconButton.delete(
                                        onPressed:
                                            () =>
                                                _toggleContractSelection(item),
                                      )
                                      : CustomIconButton.add(
                                        onPressed:
                                            () =>
                                                _toggleContractSelection(item),
                                      ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: commonCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyle.ts14M(color: AppColor.grey)),
          verticalSpacing(),
          ...children,
        ],
      ),
    );
  }
}
