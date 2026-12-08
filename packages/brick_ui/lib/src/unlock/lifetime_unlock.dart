import 'dart:async';

import 'package:flutter/foundation.dart';

sealed class LifetimeUnlockState {
  const new();

  bool get isUnlocked => this is LifetimeUnlocked;
}

final class LifetimeLocked extends LifetimeUnlockState {
  const new();
}

final class LifetimePending extends LifetimeUnlockState {
  const new();
}

final class LifetimeUnlocked extends LifetimeUnlockState {
  const new();
}

enum LifetimeUnlockFailure { cancelled, storeUnavailable, notFound, unknown }

final class LifetimeUnlockFailed extends LifetimeUnlockState {
  const new(this.reason);

  final LifetimeUnlockFailure reason;
}

@immutable
class LifetimeUnlockProduct {
  const new({required this.id, required this.priceLabel});

  final String id;
  final String priceLabel;
}

abstract interface class LifetimeUnlockStore {
  LifetimeUnlockState get current;

  Stream<LifetimeUnlockState> watch();

  Future<LifetimeUnlockProduct?> product();

  Future<LifetimeUnlockState> purchase();

  Future<LifetimeUnlockState> restore();
}

class MemoryLifetimeUnlockStore implements LifetimeUnlockStore {
  new({
    bool unlocked = false,
    this.catalog = const LifetimeUnlockProduct(
      id: 'brick.lifetime',
      priceLabel: '',
    ),
    this.purchaseOutcome = const LifetimeUnlocked(),
    this.ownedInStore = false,
  }) : _state = unlocked ? const LifetimeUnlocked() : const LifetimeLocked();

  final _changes = StreamController<LifetimeUnlockState>.broadcast();
  LifetimeUnlockState _state;
  LifetimeUnlockProduct? catalog;
  LifetimeUnlockState purchaseOutcome;
  bool ownedInStore;

  @override
  LifetimeUnlockState get current => _state;

  @override
  Stream<LifetimeUnlockState> watch() async* {
    yield _state;
    yield* _changes.stream;
  }

  @override
  Future<LifetimeUnlockProduct?> product() async => catalog;

  @override
  Future<LifetimeUnlockState> purchase() async {
    if (_state.isUnlocked) return _state;
    if (catalog == null) {
      return _settle(
        const LifetimeUnlockFailed(LifetimeUnlockFailure.notFound),
      );
    }
    _emit(const LifetimePending());
    if (purchaseOutcome.isUnlocked) ownedInStore = true;
    return _settle(purchaseOutcome);
  }

  @override
  Future<LifetimeUnlockState> restore() async {
    if (_state.isUnlocked) return _state;
    return _settle(
      ownedInStore ? const LifetimeUnlocked() : const LifetimeLocked(),
    );
  }

  LifetimeUnlockState _settle(LifetimeUnlockState outcome) {
    _emit(outcome is LifetimeUnlockFailed ? const LifetimeLocked() : outcome);
    return outcome;
  }

  void _emit(LifetimeUnlockState state) {
    _state = state;
    _changes.add(state);
  }

  Future<void> dispose() => _changes.close();
}
