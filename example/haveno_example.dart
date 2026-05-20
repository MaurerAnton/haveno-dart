import 'package:haveno_dart/haveno.dart';

/// Example usage of the haveno_dart library.
void main() async {
  // Connect to a running Haveno daemon
  final client = HavenoClient('http://localhost:8079', 'my_password', enableLogging: true);

  try {
    // Check if app is initialized
    final initialized = await client.isAppInitialized();
    print('App initialized: $initialized');

    if (!initialized) {
      print('Please initialize the app first via the Haveno desktop client.');
      await client.disconnect();
      return;
    }

    // Open account
    await client.openAccount('my_password');
    print('Account opened.');

    // Get version
    final version = await client.getVersion();
    print('Haveno version: $version');

    // Get balances
    final balances = await client.getBalances();
    print('Balance: ${HavenoUtils.atomicUnitsToXmr(balances.balance)} XMR');
    print('Available: ${HavenoUtils.atomicUnitsToXmr(balances.availableBalance)} XMR');
    print('Reserved (offers): ${HavenoUtils.atomicUnitsToXmr(balances.reservedOfferBalance)} XMR');
    print('Reserved (trades): ${HavenoUtils.atomicUnitsToXmr(balances.reservedTradeBalance)} XMR');

    // Get primary address
    final address = await client.getXmrPrimaryAddress();
    print('Primary address: $address');

    // Get new subaddress
    final subaddress = await client.getXmrNewSubaddress();
    print('New subaddress: $subaddress');

    // Get market prices
    final prices = await client.getPrices();
    print('Available prices:');
    for (final p in prices) {
      print('  ${p.currencyCode}: ${p.price}');
    }

    // Get EUR price specifically
    final eurPrice = await client.getPrice('EUR');
    print('EUR price: $eurPrice');

    // Get available payment methods
    final methods = await client.getPaymentMethods();
    print('Payment methods: ${methods.map((m) => m.id).join(', ')}');

    // Get EUR offers (buy XMR = SELL offers from counterparty)
    final buyOffers = await client.getOffers('EUR', direction: OfferDirection.buy);
    print('Buy XMR offers (EUR): ${buyOffers.length}');
    for (final offer in buyOffers.take(3)) {
      print('  ${offer.id}: ${HavenoUtils.atomicUnitsToXmr(offer.amount)} XMR @ ${offer.price}');
    }

    // Get sell offers
    final sellOffers = await client.getOffers('EUR', direction: OfferDirection.sell);
    print('Sell XMR offers (EUR): ${sellOffers.length}');

    // Get payment accounts
    final paymentAccounts = await client.getPaymentAccounts();
    print('Payment accounts: ${paymentAccounts.length}');

    // Get trades
    final trades = await client.getTrades();
    print('Active trades: ${trades.length}');
    for (final trade in trades) {
      print('  ${trade.tradeId}: ${trade.state} — ${HavenoUtils.atomicUnitsToXmr(trade.amount)} XMR');
    }

    // Trade statistics
    final stats = await client.getTradeStatistics();
    print('Trade stats entries: ${stats.length}');

  } catch (e) {
    print('Error: $e');
  } finally {
    await client.disconnect();
    print('Disconnected.');
  }
}
