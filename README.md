# haveno_dart

Dart client library for the [Haveno](https://haveno.exchange) decentralized exchange gRPC API.  
Port of [haveno-ts](https://github.com/haveno-dex/haveno-ts) (TypeScript).

## Features

- Full Haveno daemon gRPC API coverage (58 methods)
- Account management (create, open, close, backup, restore, change password)
- XMR wallet operations (balances, addresses, transactions, sweep)
- Offer creation, editing, activation, cancellation
- Trade execution (take offer, confirm payment, complete trade)
- Dispute handling (open, resolve, chat)
- Market data (prices, depth)
- Payment account management (CRUD, form validation)
- Monero node management (connections, auto-switch)
- Dispute agent registration
- Trade statistics
- Notification listener support

## Installation

```yaml
dependencies:
  haveno_dart: ^0.1.0
```

## Quick Start

```dart
import 'package:haveno_dart/haveno.dart';

void main() async {
  final client = HavenoClient('http://localhost:8079', 'password');

  // Open account
  await client.openAccount('password');

  // Get version
  final version = await client.getVersion();
  print('Haveno v$version');

  // Get XMR balance
  final balances = await client.getBalances();
  print('Balance: ${HavenoUtils.atomicUnitsToXmr(balances.balance)} XMR');

  // Get offers
  final offers = await client.getOffers('EUR');
  for (final o in offers.take(5)) {
    print('${HavenoUtils.atomicUnitsToXmr(o.amount)} XMR @ ${o.price} EUR');
  }

  // Create a buy offer
  final offer = await client.postOffer(PostOfferConfig(
    currencyCode: 'EUR',
    direction: OfferDirection.buy,
    amount: HavenoUtils.xmrToAtomicUnits(0.1),
    paymentAccountId: 'my_sepa_account',
    paymentMethodId: 'SEPA',
    price: 150.0,
    useMarketBasedPrice: true,
    percentageFromPrice: 1.0,
  ));

  await client.disconnect();
}
```

## gRPC Code Generation

This library includes a JSON-based transport layer by default. For full gRPC binary transport:

1. Install protoc and protoc-gen-dart:
```bash
dart pub global activate protoc_plugin
```

2. Generate stubs:
```bash
protoc --dart_out=grpc:lib/src/protobuf/ proto/grpc.proto proto/pb.proto
```

3. Replace `_grpcCall()` in `lib/src/haveno_client.dart` with generated client calls.

## Bounty

Port of Haveno API library from TypeScript to Dart ([Monero Bounty #166](https://bounties.monero.social/posts/166)).

## License

Apache-2.0
