import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/features/cards/domain/entities/bank_card_entity.dart';
import 'package:my_app/features/cards/presentation/cubit/cards_state.dart';
import 'package:uuid/uuid.dart';

class CardsCubit extends Cubit<CardsState> {
  CardsCubit() : super(const CardsState());

  static const _uuid = Uuid();

  void addCard({
    required String holderName,
    required String number,
    required String expiry,
    required double balanceUsd,
  }) {
    final card = BankCardEntity(
      id: _uuid.v4(),
      holderName: holderName,
      number: number,
      expiry: expiry,
      balanceUsd: balanceUsd,
    );
    emit(state.copyWith(bankCards: [...state.bankCards, card]));
  }

  void removeCard(String id) {
    emit(
      state.copyWith(
        bankCards: state.bankCards.where((c) => c.id != id).toList(),
      ),
    );
  }

  /// Returns null on success, or a short error key on failure.
  String? transferToSportGames({
    required String cardId,
    required double amountUsd,
  }) {
    if (amountUsd <= 0) {
      return 'transfer.errorInvalid';
    }
    final idx = state.bankCards.indexWhere((c) => c.id == cardId);
    if (idx < 0) {
      return 'transfer.errorNoCard';
    }
    final card = state.bankCards[idx];
    if (card.balanceUsd < amountUsd) {
      return 'transfer.errorInsufficient';
    }
    final updatedCard = card.copyWith(balanceUsd: card.balanceUsd - amountUsd);
    final updatedCards = List<BankCardEntity>.from(state.bankCards);
    updatedCards[idx] = updatedCard;
    emit(
      state.copyWith(
        bankCards: updatedCards,
        sportGamesBalance: state.sportGamesBalance + amountUsd,
        lastTransferAmount: amountUsd,
      ),
    );
    return null;
  }

  void clearLastTransfer() {
    emit(state.copyWith(clearLastTransfer: true));
  }
}
