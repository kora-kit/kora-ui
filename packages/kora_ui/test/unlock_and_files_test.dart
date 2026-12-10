import 'package:flutter_test/flutter_test.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('a purchase unlocks and later restores without buying again', () async {
    final store = MemoryLifetimeUnlockStore();
    final seen = <LifetimeUnlockState>[];
    final subscription = store.watch().listen(seen.add);
    await Future<void>.delayed(Duration.zero);
    expect((await store.purchase()).isUnlocked, isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(seen.first, isA<LifetimeLocked>());
    expect(seen.whereType<LifetimePending>(), isNotEmpty);
    expect(seen.last, isA<LifetimeUnlocked>());
    await subscription.cancel();

    final reinstalled = MemoryLifetimeUnlockStore(ownedInStore: true);
    expect(reinstalled.current.isUnlocked, isFalse);
    expect((await reinstalled.restore()).isUnlocked, isTrue);
  });

  test('a failed or cancelled purchase leaves the app locked', () async {
    final store = MemoryLifetimeUnlockStore(
      purchaseOutcome: const LifetimeUnlockFailed(
        LifetimeUnlockFailure.cancelled,
      ),
    );
    expect(await store.purchase(), isA<LifetimeUnlockFailed>());
    expect(store.current.isUnlocked, isFalse);
    expect((await store.restore()).isUnlocked, isFalse);
  });

  testWidgets('the gate swaps to paid content when the store unlocks', (
    tester,
  ) async {
    final store = MemoryLifetimeUnlockStore();
    await tester.pumpWidget(
      MaterialApp(
        theme: KoraTheme.light(),
        home: LifetimeUnlockGate(
          store: store,
          unlocked: (_) => const Text('paid'),
          locked: (_, _) => const Text('locked'),
        ),
      ),
    );
    expect(find.text('locked'), findsOneWidget);
    await store.purchase();
    await tester.pumpAndSettle();
    expect(find.text('paid'), findsOneWidget);
    expect(find.text('locked'), findsNothing);
  });

  test('the file picker reports denial, cancel, size and success', () async {
    const small = KoraPickedFile(
      path: '/t/a.pdf',
      name: 'a.pdf',
      sizeBytes: 10,
    );
    const big = KoraPickedFile(path: '/t/b.pdf', name: 'b.pdf', sizeBytes: 99);
    final picker = MemoryKoraFilePicker(denied: {KoraFileSource.camera});
    const files = KoraFileRequest(source: KoraFileSource.files);
    expect(
      await picker.pick(const KoraFileRequest(source: KoraFileSource.camera)),
      isA<KoraPickDenied>(),
    );
    expect(await picker.pick(files), isA<KoraPickCancelled>());
    picker.files = [small, big];
    final one = await picker.pick(files);
    expect((one as KoraPicked).files, [small]);
    final capped = await picker.pick(
      const KoraFileRequest(
        source: KoraFileSource.files,
        allowMultiple: true,
        maxBytes: 50,
      ),
    );
    expect((capped as KoraPickTooLarge).file, big);
  });
}
