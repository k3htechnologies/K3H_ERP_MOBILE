import 'package:k3h_erp_app/utils/functions/common_function.dart';

class ModuleApprovalReportModel {
  int employeeId;
  String employeeName;
  String emailId;
  int myApprovalCount;
  String mobileNumber;

  ModuleApprovalReportModel({
    required this.employeeId,
    required this.employeeName,
    required this.emailId,
    required this.myApprovalCount,
    required this.mobileNumber,
  });

  factory ModuleApprovalReportModel.fromJson(Map<String, dynamic> json) =>
      ModuleApprovalReportModel(
        employeeId: parseValue<int>(json, "EmployeeId"),
        employeeName: parseValue<String>(json, "EmployeeName"),
        emailId: parseValue<String>(json, "EmailId"),
        myApprovalCount: parseValue<int>(json, "MyApprovalCount"),
        mobileNumber: parseValue<String>(json, "MobileNumber"),
      );

  Map<String, dynamic> toJson() => {
    "EmployeeId": employeeId,
    "EmployeeName": employeeName,
    "EmailId": emailId,
    "MyApprovalCount": myApprovalCount,
    "MobileNumber": mobileNumber,
  };
}
