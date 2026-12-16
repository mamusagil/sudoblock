import 'package:flutter_bloc/flutter_bloc.dart';

import 'premium_state.dart';
import 'premium_storage.dart';
import 'purchase_service.dart';

class PremiumCubit extends Cubit<PremiumState> {
  PremiumCubit(this.service, {PremiumStorage? storage})
    : _storage = storage ?? PremiumStorage(),
      super(const PremiumState());

  final PurchaseService service;
  final PremiumStorage _storage;

  Future<void> load() async {
    emit(await _storage.load());
    await service.init(() {
      if (!isClosed && !state.isPremium) _unlock();
    });
    // Product details (the price) arrive after init; refresh the UI.
    if (!isClosed) emit(state.copyWith());
  }

  /// Counts a Place blocks game against the free allowance. Call once per
  /// game, when its first piece is placed.
  void registerPlaceGameStarted() {
    if (state.isPremium) return;
    final used = state.freeGamesUsed + 1;
    emit(state.copyWith(freeGamesUsed: used));
    _storage.saveFreeGamesUsed(used);
  }

  Future<bool> buy() async {
    final ok = await service.buy();
    if (ok) await _unlock();
    return ok;
  }

  Future<bool> restore() async {
    final ok = await service.restore();
    if (ok) await _unlock();
    return ok;
  }

  Future<void> _unlock() async {
    emit(state.copyWith(isPremium: true));
    await _storage.savePremium(true);
  }
}
