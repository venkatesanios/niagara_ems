import 'package:equatable/equatable.dart';

class PayslipEntity extends Equatable {
  final String id;
  final String employeeId;
  final String month;
  final double basic;
  final double hra;
  final double lta;
  final double specialAllowance;
  final double pfDeduction;
  final double taxDeduction;
  final double netPay;

  const PayslipEntity({
    required this.id,
    required this.employeeId,
    required this.month,
    required this.basic,
    required this.hra,
    required this.lta,
    required this.specialAllowance,
    required this.pfDeduction,
    required this.taxDeduction,
    required this.netPay,
  });

  @override
  List<Object?> get props => [
        id,
        employeeId,
        month,
        basic,
        hra,
        lta,
        specialAllowance,
        pfDeduction,
        taxDeduction,
        netPay,
      ];
}
