import 'package:k3h_erp_app/utils/functions/common_function.dart';

class MaterialRequisitionStagesSummaryModel {
  int materialRequisitionId;
  String systemGeneratedCode;
  int projectId;
  String materialRequisitionStatus;
  String requisitionApprovalStatus;
  int materialRequisitionDetailId;
  String uniquekey;
  String materialRequisitionType;
  String level1Name;
  String level2Name;
  String level3Name;
  String level4Name;
  String level4SubMaterialUomCode;
  String level4SubMaterialUom;
  int materialMasterId;
  String materialName;
  String materialCode;
  String subMaterialName;
  int subMaterialMasterId;
  double materialQuantity;
  int uomMasterId;
  String uomCode;
  String uom;
  DateTime? requiredDate;
  String remark;
  String materialApprovalStatus;
  DateTime? requisitionAppliedDate;
  DateTime? requisitionApprovedDate;
  String requisitionStageStatus;
  DateTime? enquiryFloatDate;
  int totalEnquiryCount;
  String enquiryStageStatus;
  DateTime? quotationReceivedDate;
  DateTime? lastQuotationReceivedDate;
  int totalQuotationReceivedCount;
  String quotationStageStatus;
  int materialRequisitionDetailEnquiryId;
  int finalizedVendorId;
  String vendorName;
  String vendorCompanyName;
  String vendorSystemGeneratedCode;
  String finalizedVendorApprovalStatus;
  DateTime? finalizedVendorApprovedDate;
  String finalizedVendorStageStatus;
  double materialAmount;
  int materialRequisitionPurchaseOrderId;
  String pOSystemGeneratedCode;
  DateTime? purchaseOrderGeneratedDate;
  String purchaseOrderURL;
  String pOStageStatus;
  DateTime? firstMaterialReceivedDate;
  DateTime? lastMaterialReceivedDate;
  int totalGRNCount;
  double totalReceivedMaterialQuantity;
  double pendingMaterialQuantity;
  DateTime? materialReceivedCompletedDate;
  String gRNStageStatus;
  DateTime? invoiceReceivedDate;
  DateTime? lastInvoiceReceivedDate;
  int totalInvoiceCount;
  int approvedInvoiceCount;
  String invoiceStageStatus;
  String currentStage;
  int clientRegistrationId;

  MaterialRequisitionStagesSummaryModel({
    required this.materialRequisitionId,
    required this.systemGeneratedCode,
    required this.projectId,
    required this.materialRequisitionStatus,
    required this.requisitionApprovalStatus,
    required this.materialRequisitionDetailId,
    required this.uniquekey,
    required this.materialRequisitionType,
    required this.level1Name,
    required this.level2Name,
    required this.level3Name,
    required this.level4Name,
    required this.level4SubMaterialUomCode,
    required this.level4SubMaterialUom,
    required this.materialMasterId,
    required this.materialName,
    required this.materialCode,
    required this.subMaterialName,
    required this.subMaterialMasterId,
    required this.materialQuantity,
    required this.uomMasterId,
    required this.uomCode,
    required this.uom,
    required this.requiredDate,
    required this.remark,
    required this.materialApprovalStatus,
    required this.requisitionAppliedDate,
    required this.requisitionApprovedDate,
    required this.requisitionStageStatus,
    required this.enquiryFloatDate,
    required this.totalEnquiryCount,
    required this.enquiryStageStatus,
    required this.quotationReceivedDate,
    required this.lastQuotationReceivedDate,
    required this.totalQuotationReceivedCount,
    required this.quotationStageStatus,
    required this.materialRequisitionDetailEnquiryId,
    required this.finalizedVendorId,
    required this.vendorName,
    required this.vendorCompanyName,
    required this.vendorSystemGeneratedCode,
    required this.finalizedVendorApprovalStatus,
    required this.finalizedVendorApprovedDate,
    required this.finalizedVendorStageStatus,
    required this.materialAmount,
    required this.materialRequisitionPurchaseOrderId,
    required this.pOSystemGeneratedCode,
    required this.purchaseOrderGeneratedDate,
    required this.purchaseOrderURL,
    required this.pOStageStatus,
    required this.firstMaterialReceivedDate,
    required this.lastMaterialReceivedDate,
    required this.totalGRNCount,
    required this.totalReceivedMaterialQuantity,
    required this.pendingMaterialQuantity,
    required this.materialReceivedCompletedDate,
    required this.gRNStageStatus,
    required this.invoiceReceivedDate,
    required this.lastInvoiceReceivedDate,
    required this.totalInvoiceCount,
    required this.approvedInvoiceCount,
    required this.invoiceStageStatus,
    required this.currentStage,
    required this.clientRegistrationId,
  });

  factory MaterialRequisitionStagesSummaryModel.fromJson(
    Map<String, dynamic> json,
  ) => MaterialRequisitionStagesSummaryModel(
    materialRequisitionId: parseValue<int>(json, "MaterialRequisitionId"),
    systemGeneratedCode: parseValue<String>(json, "SystemGeneratedCode"),
    projectId: parseValue<int>(json, "ProjectId"),
    materialRequisitionStatus: parseValue<String>(
      json,
      "MaterialRequisitionStatus",
    ),
    requisitionApprovalStatus: parseValue<String>(
      json,
      "RequisitionApprovalStatus",
    ),
    materialRequisitionDetailId: parseValue<int>(
      json,
      "MaterialRequisitionDetailId",
    ),
    uniquekey: parseValue<String>(json, "Uniquekey"),
    materialRequisitionType: parseValue<String>(
      json,
      "MaterialRequisitionType",
    ),
    level1Name: parseValue<String>(json, "Level1Name"),
    level2Name: parseValue<String>(json, "Level2Name"),
    level3Name: parseValue<String>(json, "Level3Name"),
    level4Name: parseValue<String>(json, "Level4Name"),
    level4SubMaterialUomCode: parseValue<String>(
      json,
      "Level4SubMaterialUomCode",
    ),
    level4SubMaterialUom: parseValue<String>(json, "Level4SubMaterialUom"),
    materialMasterId: parseValue<int>(json, "MaterialMasterId"),
    materialName: parseValue<String>(json, "MaterialName"),
    materialCode: parseValue<String>(json, "MaterialCode"),
    subMaterialName: parseValue<String>(json, "SubMaterialName"),
    subMaterialMasterId: parseValue<int>(json, "SubMaterialMasterId"),
    materialQuantity: parseValue<double>(json, "MaterialQuantity"),
    uomMasterId: parseValue<int>(json, "UomMasterId"),
    uomCode: parseValue<String>(json, "UomCode"),
    uom: parseValue<String>(json, "Uom"),
    requiredDate:
        json["RequiredDate"] == null
            ? null
            : parseValue<DateTime>(json, "RequiredDate"),
    remark: parseValue<String>(json, "Remark"),
    materialApprovalStatus: parseValue<String>(json, "MaterialApprovalStatus"),
    requisitionAppliedDate:
        json["RequisitionAppliedDate"] == null
            ? null
            : parseValue<DateTime>(json, "RequisitionAppliedDate"),
    requisitionApprovedDate: parseValue<DateTime>(
      json,
      "RequisitionApprovedDate",
    ),
    requisitionStageStatus: parseValue<String>(json, "RequisitionStageStatus"),
    enquiryFloatDate:
        json["EnquiryFloatDate"] == null
            ? null
            : parseValue<DateTime>(json, "EnquiryFloatDate"),
    totalEnquiryCount: parseValue<int>(json, "TotalEnquiryCount"),
    enquiryStageStatus: parseValue<String>(json, "EnquiryStageStatus"),
    quotationReceivedDate:
        json["QuotationReceivedDate"] == null
            ? null
            : parseValue<DateTime>(json, "QuotationReceivedDate"),
    lastQuotationReceivedDate:
        json["LastQuotationReceivedDate"] == null
            ? null
            : parseValue<DateTime>(json, "LastQuotationReceivedDate"),
    totalQuotationReceivedCount: parseValue<int>(
      json,
      "TotalQuotationReceivedCount",
    ),
    quotationStageStatus: parseValue<String>(json, "QuotationStageStatus"),
    materialRequisitionDetailEnquiryId: parseValue<int>(
      json,
      "MaterialRequisitionDetailEnquiryId",
    ),
    finalizedVendorId: parseValue<int>(json, "FinalizedVendorId"),
    vendorName: parseValue<String>(json, "VendorName"),
    vendorCompanyName: parseValue<String>(json, "VendorCompanyName"),
    vendorSystemGeneratedCode: parseValue<String>(
      json,
      "VendorSystemGeneratedCode",
    ),
    finalizedVendorApprovalStatus: parseValue<String>(
      json,
      "FinalizedVendorApprovalStatus",
    ),
    finalizedVendorApprovedDate:
        json["FinalizedVendorApprovedDate"] == null
            ? null
            : parseValue<DateTime>(json, "FinalizedVendorApprovedDate"),
    finalizedVendorStageStatus: parseValue<String>(
      json,
      "FinalizedVendorStageStatus",
    ),
    materialAmount: parseValue<double>(json, "MaterialAmount"),
    materialRequisitionPurchaseOrderId: parseValue<int>(
      json,
      "MaterialRequisitionPurchaseOrderId",
    ),
    pOSystemGeneratedCode: parseValue<String>(json, "POSystemGeneratedCode"),
    purchaseOrderGeneratedDate:
        json["PurchaseOrderGeneratedDate"] == null
            ? null
            : parseValue<DateTime>(json, "PurchaseOrderGeneratedDate"),
    purchaseOrderURL: parseValue<String>(json, "PurchaseOrderURL"),
    pOStageStatus: parseValue<String>(json, "POStageStatus"),
    firstMaterialReceivedDate:
        json["FirstMaterialReceivedDate"] == null
            ? null
            : parseValue<DateTime>(json, "FirstMaterialReceivedDate"),
    lastMaterialReceivedDate:
        json["LastMaterialReceivedDate"] == null
            ? null
            : parseValue<DateTime>(json, "LastMaterialReceivedDate"),
    totalGRNCount: parseValue<int>(json, "TotalGRNCount"),
    totalReceivedMaterialQuantity: parseValue<double>(
      json,
      "TotalReceivedMaterialQuantity",
    ),
    pendingMaterialQuantity: parseValue<double>(
      json,
      "PendingMaterialQuantity",
    ),
    materialReceivedCompletedDate:
        json["MaterialReceivedCompletedDate"] == null
            ? null
            : parseValue<DateTime>(json, "MaterialReceivedCompletedDate"),
    gRNStageStatus: parseValue<String>(json, "GRNStageStatus"),
    invoiceReceivedDate:
        json["InvoiceReceivedDate"] == null
            ? null
            : parseValue<DateTime>(json, "InvoiceReceivedDate"),
    lastInvoiceReceivedDate:
        json["LastInvoiceReceivedDate"] == null
            ? null
            : parseValue<DateTime>(json, "LastInvoiceReceivedDate"),
    totalInvoiceCount: parseValue<int>(json, "TotalInvoiceCount"),
    approvedInvoiceCount: parseValue<int>(json, "ApprovedInvoiceCount"),
    invoiceStageStatus: parseValue<String>(json, "InvoiceStageStatus"),
    currentStage: parseValue<String>(json, "CurrentStage"),
    clientRegistrationId: parseValue<int>(json, "ClientRegistrationId"),
  );

  Map<String, dynamic> toJson() => {
    "MaterialRequisitionId": materialRequisitionId,
    "SystemGeneratedCode": systemGeneratedCode,
    "ProjectId": projectId,
    "MaterialRequisitionStatus": materialRequisitionStatus,
    "RequisitionApprovalStatus": requisitionApprovalStatus,
    "MaterialRequisitionDetailId": materialRequisitionDetailId,
    "Uniquekey": uniquekey,
    "MaterialRequisitionType": materialRequisitionType,
    "Level1Name": level1Name,
    "Level2Name": level2Name,
    "Level3Name": level3Name,
    "Level4Name": level4Name,
    "Level4SubMaterialUomCode": level4SubMaterialUomCode,
    "Level4SubMaterialUom": level4SubMaterialUom,
    "MaterialMasterId": materialMasterId,
    "MaterialName": materialName,
    "MaterialCode": materialCode,
    "SubMaterialName": subMaterialName,
    "SubMaterialMasterId": subMaterialMasterId,
    "MaterialQuantity": materialQuantity,
    "UomMasterId": uomMasterId,
    "UomCode": uomCode,
    "Uom": uom,
    "RequiredDate": requiredDate,
    "Remark": remark,
    "MaterialApprovalStatus": materialApprovalStatus,
    "RequisitionAppliedDate": requisitionAppliedDate,
    "RequisitionApprovedDate": requisitionApprovedDate,
    "RequisitionStageStatus": requisitionStageStatus,
    "EnquiryFloatDate": enquiryFloatDate,
    "TotalEnquiryCount": totalEnquiryCount,
    "EnquiryStageStatus": enquiryStageStatus,
    "QuotationReceivedDate": quotationReceivedDate,
    "LastQuotationReceivedDate": lastQuotationReceivedDate,
    "TotalQuotationReceivedCount": totalQuotationReceivedCount,
    "QuotationStageStatus": quotationStageStatus,
    "MaterialRequisitionDetailEnquiryId": materialRequisitionDetailEnquiryId,
    "FinalizedVendorId": finalizedVendorId,
    "VendorName": vendorName,
    "VendorCompanyName": vendorCompanyName,
    "VendorSystemGeneratedCode": vendorSystemGeneratedCode,
    "FinalizedVendorApprovalStatus": finalizedVendorApprovalStatus,
    "FinalizedVendorApprovedDate": finalizedVendorApprovedDate,
    "FinalizedVendorStageStatus": finalizedVendorStageStatus,
    "MaterialAmount": materialAmount,
    "MaterialRequisitionPurchaseOrderId": materialRequisitionPurchaseOrderId,
    "POSystemGeneratedCode": pOSystemGeneratedCode,
    "PurchaseOrderGeneratedDate": purchaseOrderGeneratedDate,
    "PurchaseOrderURL": purchaseOrderURL,
    "POStageStatus": pOStageStatus,
    "FirstMaterialReceivedDate": firstMaterialReceivedDate,
    "LastMaterialReceivedDate": lastMaterialReceivedDate,
    "TotalGRNCount": totalGRNCount,
    "TotalReceivedMaterialQuantity": totalReceivedMaterialQuantity,
    "PendingMaterialQuantity": pendingMaterialQuantity,
    "MaterialReceivedCompletedDate": materialReceivedCompletedDate,
    "GRNStageStatus": gRNStageStatus,
    "InvoiceReceivedDate": invoiceReceivedDate,
    "LastInvoiceReceivedDate": lastInvoiceReceivedDate,
    "TotalInvoiceCount": totalInvoiceCount,
    "ApprovedInvoiceCount": approvedInvoiceCount,
    "InvoiceStageStatus": invoiceStageStatus,
    "CurrentStage": currentStage,
    "ClientRegistrationId": clientRegistrationId,
  };
}
