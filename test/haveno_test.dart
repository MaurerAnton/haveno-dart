import 'package:test/test.dart';
import 'package:haveno_dart/haveno.dart';

void main() {
  group('HavenoUtils', () {
    test('xmrToAtomicUnits', () {
      expect(HavenoUtils.xmrToAtomicUnits(1.0), BigInt.from(1000000000000));
      expect(HavenoUtils.xmrToAtomicUnits(0.5), BigInt.from(500000000000));
      expect(HavenoUtils.xmrToAtomicUnits(0.000000000001), BigInt.from(1));
    });

    test('atomicUnitsToXmr', () {
      expect(HavenoUtils.atomicUnitsToXmr(BigInt.from(1000000000000)), closeTo(1.0, 0.000001));
      expect(HavenoUtils.atomicUnitsToXmr(BigInt.from(500000000000)), closeTo(0.5, 0.000001));
    });

    test('divide', () {
      expect(HavenoUtils.divide(BigInt.from(500000000000), BigInt.from(1000000000000)), closeTo(0.5, 0.000001));
      expect(HavenoUtils.divide(BigInt.from(100), BigInt.from(0)), equals(0));
    });

    test('multiply', () {
      final result = HavenoUtils.multiply(BigInt.from(1000), 5);
      expect(result, BigInt.from(5000));
    });

    test('percentageDiff', () {
      expect(HavenoUtils.percentageDiff(BigInt.from(100), BigInt.from(90)), closeTo(10.0, 0.01));
      expect(HavenoUtils.percentageDiff(BigInt.from(0), BigInt.from(0)), equals(0));
    });

    test('abs', () {
      expect(HavenoUtils.abs(BigInt.from(-5)), BigInt.from(5));
      expect(HavenoUtils.abs(BigInt.from(5)), BigInt.from(5));
    });

    test('max', () {
      expect(HavenoUtils.max(BigInt.from(10), BigInt.from(5)), BigInt.from(10));
    });
  });

  group('HavenoError', () {
    test('toString with code', () {
      final e = HavenoError('test error', 500);
      expect(e.toString(), contains('500'));
      expect(e.toString(), contains('test error'));
    });

    test('toString without code', () {
      final e = HavenoError('test error');
      expect(e.toString(), contains('test error'));
    });
  });

  group('PostOfferConfig', () {
    test('toJson', () {
      final config = PostOfferConfig(
        currencyCode: 'EUR',
        direction: OfferDirection.buy,
        amount: BigInt.from(1000000000000),
        paymentAccountId: 'acc1',
        paymentMethodId: 'SEPA',
        price: 150.0,
        useMarketBasedPrice: true,
      );
      final json = config.toJson();
      expect(json['currencyCode'], 'EUR');
      expect(json['direction'], 'buy');
      expect(json['amount'], '1000000000000');
      expect(json['paymentAccountId'], 'acc1');
      expect(json['paymentMethodId'], 'SEPA');
      expect(json['price'], 150.0);
      expect(json['useMarketBasedPrice'], true);
    });
  });

  group('TaskLooper', () {
    test('start and stop', () async {
      var count = 0;
      final looper = TaskLooper(() async {
        count++;
      });
      looper.start(const Duration(milliseconds: 10));
      await Future.delayed(const Duration(milliseconds: 45));
      looper.stop();
      // Should have run ~3-4 times
      expect(count, greaterThanOrEqualTo(2));
    });
  });

  group('Protobuf types', () {
    test('XmrBalanceInfo', () {
      final b = const XmrBalanceInfo(
        balance: BigInt.zero,
        availableBalance: BigInt.zero,
        pendingBalance: BigInt.zero,
        reservedOfferBalance: BigInt.zero,
        reservedTradeBalance: BigInt.zero,
      );
      expect(b.balance, BigInt.zero);
    });

    test('OfferInfo', () {
      final o = OfferInfo(
        id: 'test1',
        direction: OfferDirection.buy,
        price: BigInt.from(150000000),
        amount: BigInt.from(1000000000000),
        minAmount: BigInt.from(100000000000),
        makerFeePct: 0.001,
        takerFeePct: 0.003,
        penaltyFeePct: 0.01,
        buyerSecurityDepositPct: 0.15,
        sellerSecurityDepositPct: 0.15,
        volume: BigInt.zero,
        minVolume: BigInt.zero,
        paymentAccountId: 'acc1',
        paymentMethodId: 'SEPA',
        baseCurrencyCode: 'XMR',
        counterCurrencyCode: 'EUR',
        date: BigInt.zero,
        state: 'AVAILABLE',
        isActivated: true,
        isMyOffer: false,
      );
      expect(o.id, 'test1');
      expect(o.direction, OfferDirection.buy);
    });

    test('TradeInfo', () {
      final offer = OfferInfo(
        id: 'offer1',
        direction: OfferDirection.buy,
        price: BigInt.from(150),
        amount: BigInt.from(1000),
        minAmount: BigInt.from(100),
        makerFeePct: 0.001,
        takerFeePct: 0.003,
        penaltyFeePct: 0.01,
        buyerSecurityDepositPct: 0.15,
        sellerSecurityDepositPct: 0.15,
        volume: BigInt.zero,
        minVolume: BigInt.zero,
        paymentAccountId: 'a1',
        paymentMethodId: 'SEPA',
        baseCurrencyCode: 'XMR',
        counterCurrencyCode: 'EUR',
        date: BigInt.zero,
        state: 'ACTIVE',
        isActivated: true,
        isMyOffer: false,
      );
      final trade = TradeInfo(
        offer: offer,
        tradeId: 'trade1',
        shortId: 'tr1',
        date: BigInt.zero,
        role: 'BUYER',
        amount: BigInt.from(1000),
        makerFee: BigInt.zero,
        takerFee: BigInt.zero,
        buyerSecurityDeposit: BigInt.zero,
        sellerSecurityDeposit: BigInt.zero,
        buyerDepositTxFee: BigInt.zero,
        sellerDepositTxFee: BigInt.zero,
        buyerPayoutTxFee: BigInt.zero,
        sellerPayoutTxFee: BigInt.zero,
        buyerPayoutAmount: BigInt.zero,
        sellerPayoutAmount: BigInt.zero,
        price: BigInt.from(150),
        state: 'OPEN',
        phase: 'DEPOSIT',
        periodState: 'ACTIVE',
      );
      expect(trade.tradeId, 'trade1');
      expect(trade.offer.id, 'offer1');
    });
  });
}
