import 'package:equatable/equatable.dart';

class BankCardEntity extends Equatable {
  const BankCardEntity({
    required this.id,
    required this.holderName,
    required this.number,
    required this.expiry,
    required this.balanceUsd,
  });

  final String id;
  final String holderName;
  final String number; // full 16-digit string, no spaces
  final String expiry; // MM/YY
  final double balanceUsd;

  String get maskedNumber {
    final digits = number.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 4) {
      return digits;
    }
    final last4 = digits.substring(digits.length - 4);
    return '•••• •••• •••• $last4';
  }

  BankCardEntity copyWith({
    String? holderName,
    String? number,
    String? expiry,
    double? balanceUsd,
  }) {
    return BankCardEntity(
      id: id,
      holderName: holderName ?? this.holderName,
      number: number ?? this.number,
      expiry: expiry ?? this.expiry,
      balanceUsd: balanceUsd ?? this.balanceUsd,
    );
  }

  @override
  List<Object?> get props => [id, holderName, number, expiry, balanceUsd];
}
