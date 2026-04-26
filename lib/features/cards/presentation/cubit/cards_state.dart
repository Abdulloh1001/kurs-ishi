import 'package:equatable/equatable.dart';
import 'package:my_app/features/cards/domain/entities/bank_card_entity.dart';

class CardsState extends Equatable {
  const CardsState({
    this.bankCards = const <BankCardEntity>[],
    this.sportGamesBalance = 0,
    this.lastTransferAmount,
  });

  final List<BankCardEntity> bankCards;
  final double sportGamesBalance;
  final double? lastTransferAmount;

  CardsState copyWith({
    List<BankCardEntity>? bankCards,
    double? sportGamesBalance,
    double? lastTransferAmount,
    bool clearLastTransfer = false,
  }) {
    return CardsState(
      bankCards: bankCards ?? this.bankCards,
      sportGamesBalance: sportGamesBalance ?? this.sportGamesBalance,
      lastTransferAmount:
          clearLastTransfer ? null : (lastTransferAmount ?? this.lastTransferAmount),
    );
  }

  @override
  List<Object?> get props => [bankCards, sportGamesBalance, lastTransferAmount];
}
