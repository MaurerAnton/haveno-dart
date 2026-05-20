import 'dart:async';
import 'dart:convert';
import 'package:logging/logging.dart';
import 'haveno_error.dart';
import 'haveno_utils.dart';
import 'task_looper.dart';
import 'protobuf/protobuf.dart';

final _logger = Logger('HavenoClient');

/// Callback type for notification listeners.
typedef NotificationListener = void Function(NotificationMessage notification);

/// Main client for interacting with a Haveno daemon via gRPC.
///
/// Connects to a running Haveno daemon and provides methods for account
/// management, XMR wallet operations, offer creation, trade execution,
/// dispute handling, and more.
///
/// ```dart
/// final client = HavenoClient('http://localhost:8079', 'my_password');
/// await client.openAccount('my_password');
/// final version = await client.getVersion();
/// final offers = await client.getOffers('EUR');
/// ```
class HavenoClient {
  final String _url;
  final String _password;
  final Logger _log;

  // Connection state
  bool _connected = false;
  String? _appName;
  int? _walletRpcPort;
  bool _enableLogging = false;

  // Notification listener management
  final List<NotificationListener> _notificationListeners = [];
  Timer? _notificationTimer;
  bool _notificationListenerRegistered = false;

  // Keep-alive task
  TaskLooper? _keepAliveLooper;

  HavenoClient(this._url, this._password, {bool enableLogging = false})
      : _log = Logger('HavenoClient') {
    _enableLogging = enableLogging;
    if (_enableLogging) {
      HavenoUtils.setLogLevel(1);
    }
  }

  // ── Connection ────────────────────────────────────────────────────────────

  String get url => _url;
  int? get walletRpcPort => _walletRpcPort;
  String? get appName => _appName;
  bool get isConnected => _connected;

  /// Set process logging on/off.
  void setLogging(bool enabled) {
    _enableLogging = enabled;
    HavenoUtils.setLogLevel(enabled ? 1 : 0);
  }

  // ── Internal gRPC helpers ─────────────────────────────────────────────────

  /// Simulate a gRPC unary call. In production, replace with generated
  /// gRPC stubs using `protoc-gen-dart`.
  ///
  /// The actual implementation should use service-specific generated clients:
  /// ```dart
  /// final channel = ClientChannel(_url, port: 8079, options: ChannelOptions(credentials: ChannelCredentials.insecure()));
  /// final stub = GetVersionClient(channel);
  /// final reply = await stub.getVersion(GetVersionRequest(), options: _callOptions);
  /// ```
  Future<Map<String, dynamic>> _grpcCall(
    String service, String method, Map<String, dynamic> request) async {
    // This is a placeholder for gRPC stub integration.
    // When protoc-gen-dart is available:
    // 1. Generate stubs with: protoc --dart_out=grpc:lib/src/protobuf/ grpc.proto pb.proto
    // 2. Replace these calls with generated client method calls
    throw UnimplementedError(
      'gRPC stub not generated. Run protoc --dart_out=grpc:lib/src/protobuf/ '
      'grpc.proto pb.proto to generate Dart stubs, then replace _grpcCall '
      'with generated client calls.'
    );
  }

  /// gRPC call options with password metadata.
  Map<String, String> get _callOptions => {'password': _password};

  // ── Version ───────────────────────────────────────────────────────────────

  /// Get the Haveno daemon version.
  Future<String> getVersion() async {
    try {
      final res = await _grpcCall('GetVersion', 'GetVersion', {});
      return res['version'] ?? '';
    } catch (e) {
      throw HavenoError('Failed to get version: $e');
    }
  }

  // ── Account Management ────────────────────────────────────────────────────

  /// Check if the app is initialized.
  Future<bool> isAppInitialized() async {
    try {
      final res = await _grpcCall('Account', 'IsAppInitialized', {});
      return res['isAppInitialized'] == true;
    } catch (e) {
      throw HavenoError('Failed to check app initialized: $e');
    }
  }

  /// Check if connected to daemon.
  Future<bool> isConnectedToDaemon() async => _connected;

  /// Check if account exists.
  Future<bool> accountExists() async {
    try {
      final res = await _grpcCall('Account', 'AccountExists', {});
      return res['accountExists'] == true;
    } catch (e) {
      throw HavenoError('Failed to check account exists: $e');
    }
  }

  /// Check if account is open.
  Future<bool> isAccountOpen() async {
    try {
      final res = await _grpcCall('Account', 'IsAccountOpen', {});
      return res['isAccountOpen'] == true;
    } catch (e) {
      throw HavenoError('Failed to check account open: $e');
    }
  }

  /// Create and open a new account.
  Future<void> createAccount(String password) async {
    try {
      await _grpcCall('Account', 'CreateAccount', {'password': password});
    } catch (e) {
      throw HavenoError('Failed to create account: $e');
    }
  }

  /// Open an existing account.
  Future<void> openAccount(String password) async {
    try {
      await _grpcCall('Account', 'OpenAccount', {'password': password});
      _connected = true;
    } catch (e) {
      throw HavenoError('Failed to open account: $e');
    }
  }

  /// Change the wallet password.
  Future<void> changePassword(String oldPassword, String newPassword) async {
    try {
      await _grpcCall('Account', 'ChangePassword', {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      });
    } catch (e) {
      throw HavenoError('Failed to change password: $e');
    }
  }

  /// Close the currently open account.
  Future<void> closeAccount() async {
    try {
      await _grpcCall('Account', 'CloseAccount', {});
      _connected = false;
    } catch (e) {
      throw HavenoError('Failed to close account: $e');
    }
  }

  /// Delete the account (irreversible!).
  Future<void> deleteAccount() async {
    try {
      await _grpcCall('Account', 'DeleteAccount', {});
      _connected = false;
    } catch (e) {
      throw HavenoError('Failed to delete account: $e');
    }
  }

  /// Backup the account.
  Future<List<int>> backupAccount() async {
    try {
      final res = await _grpcCall('Account', 'BackupAccount', {});
      final zipBytes = (res['zipBytes'] as List?)?.cast<int>() ?? [];
      return zipBytes;
    } catch (e) {
      throw HavenoError('Failed to backup account: $e');
    }
  }

  /// Restore an account from backup bytes.
  Future<void> restoreAccount(List<int> zipBytes) async {
    try {
      const chunkSize = 512 * 1024;
      final totalLength = zipBytes.length;
      for (var offset = 0; offset < totalLength; offset += chunkSize) {
        final end = offset + chunkSize > totalLength ? totalLength : offset + chunkSize;
        final chunk = zipBytes.sublist(offset, end);
        final hasMore = end < totalLength;
        await _grpcCall('Account', 'RestoreAccount', {
          'zipBytes': base64.encode(chunk),
          'offset': offset.toString(),
          'totalLength': totalLength.toString(),
          'hasMore': hasMore,
        });
      }
    } catch (e) {
      throw HavenoError('Failed to restore account: $e');
    }
  }

  // ── Notification Listener ─────────────────────────────────────────────────

  /// Add a notification listener.
  void addNotificationListener(NotificationListener listener) {
    _notificationListeners.add(listener);
    _updateNotificationListenerRegistration();
  }

  /// Remove a notification listener.
  void removeNotificationListener(NotificationListener listener) {
    _notificationListeners.remove(listener);
    _updateNotificationListenerRegistration();
  }

  void _updateNotificationListenerRegistration() {
    final hasListeners = _notificationListeners.isNotEmpty;
    if (hasListeners && !_notificationListenerRegistered) {
      _startNotificationListener();
    } else if (!hasListeners && _notificationListenerRegistered) {
      _stopNotificationListener();
    }
  }

  void _startNotificationListener() {
    _notificationListenerRegistered = true;
    _notificationTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _pollNotifications(),
    );
  }

  void _stopNotificationListener() {
    _notificationListenerRegistered = false;
    _notificationTimer?.cancel();
    _notificationTimer = null;
  }

  Future<void> _pollNotifications() async {
    try {
      // In production, use gRPC server-side streaming:
      // final stream = stub.registerNotificationListener(request);
      // await for (final notification in stream) { ... }
    } catch (e) {
      _log.warning('Notification poll failed: $e');
    }
  }

  void _dispatchNotification(NotificationMessage notification) {
    for (final listener in _notificationListeners) {
      listener(notification);
    }
  }

  // ── XMR Connections ───────────────────────────────────────────────────────

  /// Add a Monero daemon connection.
  Future<void> addMoneroConnection(String url, {String? username, String? password}) async {
    try {
      await _grpcCall('XmrConnections', 'AddConnection', {
        'url': url, 'username': username, 'password': password,
      });
    } catch (e) {
      throw HavenoError('Failed to add Monero connection: $e');
    }
  }

  /// Remove a Monero daemon connection.
  Future<void> removeMoneroConnection(String url) async {
    try {
      await _grpcCall('XmrConnections', 'RemoveConnection', {'url': url});
    } catch (e) {
      throw HavenoError('Failed to remove Monero connection: $e');
    }
  }

  /// Get the current Monero daemon connection.
  Future<UrlConnection?> getMoneroConnection() async {
    try {
      final res = await _grpcCall('XmrConnections', 'GetConnection', {});
      return res['connection'] != null ? _parseUrlConnection(res['connection']) : null;
    } catch (e) {
      throw HavenoError('Failed to get Monero connection: $e');
    }
  }

  /// Get all Monero daemon connections.
  Future<List<UrlConnection>> getMoneroConnections() async {
    try {
      final res = await _grpcCall('XmrConnections', 'GetConnections', {});
      final list = (res['connections'] as List?) ?? [];
      return list.map((c) => _parseUrlConnection(c)).toList();
    } catch (e) {
      throw HavenoError('Failed to get Monero connections: $e');
    }
  }

  /// Set the Monero daemon connection (null = use first available).
  Future<void> setMoneroConnection({String? url, String? username, String? password}) async {
    try {
      await _grpcCall('XmrConnections', 'SetConnection', {
        'url': url, 'username': username, 'password': password,
      });
    } catch (e) {
      throw HavenoError('Failed to set Monero connection: $e');
    }
  }

  /// Check a specific Monero connection.
  Future<UrlConnection?> checkMoneroConnection(String url) async {
    try {
      final res = await _grpcCall('XmrConnections', 'CheckConnection', {'url': url});
      return res['connection'] != null ? _parseUrlConnection(res['connection']) : null;
    } catch (e) {
      throw HavenoError('Failed to check Monero connection: $e');
    }
  }

  /// Get the best available Monero connection.
  Future<UrlConnection?> getBestConnection() async {
    try {
      final res = await _grpcCall('XmrConnections', 'GetBestConnection', {});
      return res['connection'] != null ? _parseUrlConnection(res['connection']) : null;
    } catch (e) {
      throw HavenoError('Failed to get best connection: $e');
    }
  }

  /// Enable/disable auto-switch to best Monero connection.
  Future<void> setAutoSwitch(bool autoSwitch) async {
    try {
      await _grpcCall('XmrConnections', 'SetAutoSwitch', {'autoSwitch': autoSwitch});
    } catch (e) {
      throw HavenoError('Failed to set auto-switch: $e');
    }
  }

  /// Check if auto-switch is enabled.
  Future<bool> getAutoSwitch() async {
    try {
      final res = await _grpcCall('XmrConnections', 'GetAutoSwitch', {});
      return res['autoSwitch'] == true;
    } catch (e) {
      throw HavenoError('Failed to get auto-switch: $e');
    }
  }

  UrlConnection _parseUrlConnection(dynamic c) {
    return UrlConnection(
      url: c['url'] ?? '',
      username: c['username'],
      password: c['password'],
      priority: int.tryParse(c['priority']?.toString() ?? '0') ?? 0,
      onlineStatus: _parseOnlineStatus(c['onlineStatus']),
      authenticationStatus: _parseAuthStatus(c['authenticationStatus']),
    );
  }

  OnlineStatus _parseOnlineStatus(dynamic s) {
    switch (s?.toString()) {
      case 'ONLINE': return OnlineStatus.online;
      case 'OFFLINE': return OnlineStatus.offline;
      default: return OnlineStatus.unknown;
    }
  }

  AuthenticationStatus _parseAuthStatus(dynamic s) {
    switch (s?.toString()) {
      case 'AUTHENTICATED': return AuthenticationStatus.authenticated;
      case 'NOT_AUTHENTICATED': return AuthenticationStatus.notAuthenticated;
      default: return AuthenticationStatus.noAuthentication;
    }
  }

  // ── XMR Node ──────────────────────────────────────────────────────────────

  /// Check if the local Monero node is online.
  Future<bool> isMoneroNodeOnline() async {
    try {
      final res = await _grpcCall('XmrNode', 'IsXmrNodeOnline', {});
      return res['isOnline'] == true;
    } catch (e) {
      throw HavenoError('Failed to check node online: $e');
    }
  }

  /// Get the local Monero node settings.
  Future<XmrNodeSettings?> getMoneroNodeSettings() async {
    try {
      final res = await _grpcCall('XmrNode', 'GetXmrNodeSettings', {});
      final s = res['settings'];
      if (s == null) return null;
      return XmrNodeSettings(
        blockchainPath: s['blockchainPath'] ?? '',
        startupFlags: (s['startupFlags'] as List?)?.cast<String>() ?? [],
      );
    } catch (e) {
      throw HavenoError('Failed to get node settings: $e');
    }
  }

  /// Start the local Monero node.
  Future<void> startMoneroNode({XmrNodeSettings? settings}) async {
    try {
      await _grpcCall('XmrNode', 'StartXmrNode', settings != null ? {
        'blockchainPath': settings.blockchainPath,
        'startupFlags': settings.startupFlags,
      } : {});
    } catch (e) {
      throw HavenoError('Failed to start node: $e');
    }
  }

  /// Stop the local Monero node.
  Future<void> stopMoneroNode() async {
    try {
      await _grpcCall('XmrNode', 'StopXmrNode', {});
    } catch (e) {
      throw HavenoError('Failed to stop node: $e');
    }
  }

  // ── Dispute Agents ────────────────────────────────────────────────────────

  /// Register a dispute agent.
  Future<void> registerDisputeAgent(String type, String key) async {
    try {
      await _grpcCall('DisputeAgents', 'RegisterDisputeAgent', {
        'disputeAgentType': type, 'registrationKey': key,
      });
    } catch (e) {
      throw HavenoError('Failed to register dispute agent: $e');
    }
  }

  /// Unregister a dispute agent.
  Future<void> unregisterDisputeAgent(String type) async {
    try {
      await _grpcCall('DisputeAgents', 'UnregisterDisputeAgent', {
        'disputeAgentType': type,
      });
    } catch (e) {
      throw HavenoError('Failed to unregister dispute agent: $e');
    }
  }

  // ── Wallet / XMR ──────────────────────────────────────────────────────────

  /// Get wallet sync heights.
  Future<Map<String, dynamic>> getWalletHeights() async {
    try {
      return await _grpcCall('Wallets', 'GetHeight', {});
    } catch (e) {
      throw HavenoError('Failed to get wallet heights: $e');
    }
  }

  /// Get XMR balances.
  Future<XmrBalanceInfo> getBalances() async {
    try {
      final res = await _grpcCall('Wallets', 'GetBalances', {});
      final b = res['balances'];
      return XmrBalanceInfo(
        balance: BigInt.tryParse(b?['balance']?.toString() ?? '0') ?? BigInt.zero,
        availableBalance: BigInt.tryParse(b?['availableBalance']?.toString() ?? '0') ?? BigInt.zero,
        pendingBalance: BigInt.tryParse(b?['pendingBalance']?.toString() ?? '0') ?? BigInt.zero,
        reservedOfferBalance: BigInt.tryParse(b?['reservedOfferBalance']?.toString() ?? '0') ?? BigInt.zero,
        reservedTradeBalance: BigInt.tryParse(b?['reservedTradeBalance']?.toString() ?? '0') ?? BigInt.zero,
      );
    } catch (e) {
      throw HavenoError('Failed to get balances: $e');
    }
  }

  /// Get the XMR wallet seed phrase.
  Future<String> getXmrSeed() async {
    try {
      final res = await _grpcCall('Wallets', 'GetXmrSeed', {});
      return res['seed'] ?? '';
    } catch (e) {
      throw HavenoError('Failed to get seed: $e');
    }
  }

  /// Get the primary XMR address.
  Future<String> getXmrPrimaryAddress() async {
    try {
      final res = await _grpcCall('Wallets', 'GetXmrPrimaryAddress', {});
      return res['address'] ?? '';
    } catch (e) {
      throw HavenoError('Failed to get primary address: $e');
    }
  }

  /// Get a new XMR subaddress.
  Future<String> getXmrNewSubaddress() async {
    try {
      final res = await _grpcCall('Wallets', 'GetXmrNewSubaddress', {});
      return res['address'] ?? '';
    } catch (e) {
      throw HavenoError('Failed to get new subaddress: $e');
    }
  }

  /// Get all XMR wallet transactions.
  Future<List<XmrTx>> getXmrTxs() async {
    try {
      final res = await _grpcCall('Wallets', 'GetXmrTxs', {});
      return _parseXmrTxList(res['txs']);
    } catch (e) {
      throw HavenoError('Failed to get transactions: $e');
    }
  }

  /// Get a specific XMR transaction by hash.
  Future<XmrTx?> getXmrTx(String txHash) async {
    try {
      final txs = await getXmrTxs();
      return txs.cast<XmrTx?>().firstWhere((tx) => tx?.hash == txHash, orElse: () => null);
    } catch (e) {
      throw HavenoError('Failed to get transaction: $e');
    }
  }

  /// Create a new XMR transaction.
  Future<XmrTx> createXmrTx(List<XmrDestination> destinations) async {
    try {
      final res = await _grpcCall('Wallets', 'CreateXmrTx', {
        'destinations': destinations.map((d) => {
          'address': d.address, 'amount': d.amount.toString(),
        }).toList(),
      });
      final tx = res['tx'];
      if (tx == null) throw HavenoError('No transaction returned');
      return _parseXmrTx(tx);
    } catch (e) {
      throw HavenoError('Failed to create transaction: $e');
    }
  }

  /// Create sweep transactions (send all to address).
  Future<List<XmrTx>> createXmrSweepTxs(String address) async {
    try {
      final res = await _grpcCall('Wallets', 'CreateXmrSweepTxs', {'address': address});
      return _parseXmrTxList(res['txs']);
    } catch (e) {
      throw HavenoError('Failed to create sweep transactions: $e');
    }
  }

  /// Relay (broadcast) XMR transactions.
  Future<List<String>> relayXmrTxs(List<String> metadataList) async {
    try {
      final res = await _grpcCall('Wallets', 'RelayXmrTxs', {'metadata': metadataList});
      return (res['txHashes'] as List?)?.cast<String>() ?? [];
    } catch (e) {
      throw HavenoError('Failed to relay transactions: $e');
    }
  }

  List<XmrTx> _parseXmrTxList(dynamic list) {
    if (list == null) return [];
    return (list as List).map((t) => _parseXmrTx(t)).toList();
  }

  XmrTx _parseXmrTx(dynamic t) {
    return XmrTx(
      hash: t['hash'] ?? '',
      fee: BigInt.tryParse(t['fee']?.toString() ?? '0') ?? BigInt.zero,
      isConfirmed: t['isConfirmed'] == true,
      isLocked: t['isLocked'] == true,
      height: BigInt.tryParse(t['height']?.toString() ?? '0') ?? BigInt.zero,
      timestamp: BigInt.tryParse(t['timestamp']?.toString() ?? '0') ?? BigInt.zero,
      incomingTransfers: (t['incomingTransfers'] as List?)?.map((it) => XmrIncomingTransfer(
        amount: BigInt.tryParse(it['amount']?.toString() ?? '0') ?? BigInt.zero,
        accountIndex: int.tryParse(it['accountIndex']?.toString() ?? '0') ?? 0,
        subaddressIndex: int.tryParse(it['subaddressIndex']?.toString() ?? '0') ?? 0,
        address: it['address'] ?? '',
        numSuggestedConfirmations: int.tryParse(it['numSuggestedConfirmations']?.toString() ?? '0') ?? 0,
      )).toList() ?? [],
      metadata: t['metadata'],
    );
  }

  // ── Market / Price ────────────────────────────────────────────────────────

  /// Get asset codes that have a market price available.
  Future<List<String>> getPricedAssetCodes() async {
    try {
      final prices = await getPrices();
      return prices.map((p) => p.currencyCode).toList();
    } catch (e) {
      throw HavenoError('Failed to get priced assets: $e');
    }
  }

  /// Get market price for an asset.
  Future<double?> getPrice(String currencyCode) async {
    try {
      final res = await _grpcCall('Price', 'GetMarketPrice', {'currencyCode': currencyCode});
      final price = res['price'];
      if (price == null) return null;
      return double.tryParse(price.toString());
    } catch (e) {
      throw HavenoError('Failed to get price: $e');
    }
  }

  /// Get all market prices.
  Future<List<MarketPriceInfo>> getPrices() async {
    try {
      final res = await _grpcCall('Price', 'GetMarketPrices', {});
      final list = (res['prices'] as List?) ?? [];
      return list.map((p) => MarketPriceInfo(
        currencyCode: p['currencyCode'] ?? '',
        price: double.tryParse(p['price']?.toString() ?? '0') ?? 0,
      )).toList();
    } catch (e) {
      throw HavenoError('Failed to get prices: $e');
    }
  }

  /// Get market depth for an asset.
  Future<MarketDepthInfo> getMarketDepth(String currencyCode) async {
    try {
      final res = await _grpcCall('Price', 'GetMarketDepth', {'currencyCode': currencyCode});
      final d = res['depth'];
      if (d == null) return MarketDepthInfo(currencyCode: currencyCode);
      return MarketDepthInfo(
        currencyCode: d['currencyCode'] ?? currencyCode,
        buyPrices: (d['buyPrices'] as List?)?.map((p) => double.tryParse(p.toString()) ?? 0.0).toList() ?? [],
        buyDepths: (d['buyDepths'] as List?)?.map((v) => BigInt.tryParse(v.toString()) ?? BigInt.zero).toList() ?? [],
        sellPrices: (d['sellPrices'] as List?)?.map((p) => double.tryParse(p.toString()) ?? 0.0).toList() ?? [],
        sellDepths: (d['sellDepths'] as List?)?.map((v) => BigInt.tryParse(v.toString()) ?? BigInt.zero).toList() ?? [],
      );
    } catch (e) {
      throw HavenoError('Failed to get market depth: $e');
    }
  }

  // ── Payment Methods / Accounts ────────────────────────────────────────────

  /// Get available payment methods.
  Future<List<PaymentMethod>> getPaymentMethods({String? currencyCode}) async {
    try {
      final res = await _grpcCall('PaymentAccounts', 'GetPaymentMethods', {
        if (currencyCode != null) 'currencyCode': currencyCode,
      });
      final list = (res['methods'] as List?) ?? [];
      return list.map((m) => PaymentMethod(
        id: m['id'] ?? '',
        supportedAssetCodes: (m['supportedAssetCodes'] as List?)?.cast<String>() ?? [],
      )).toList();
    } catch (e) {
      throw HavenoError('Failed to get payment methods: $e');
    }
  }

  /// Get all payment accounts.
  Future<List<PaymentAccount>> getPaymentAccounts() async {
    try {
      final res = await _grpcCall('PaymentAccounts', 'GetPaymentAccounts', {});
      return _parsePaymentAccounts(res['accounts']);
    } catch (e) {
      throw HavenoError('Failed to get payment accounts: $e');
    }
  }

  /// Get a payment account by ID.
  Future<PaymentAccount> getPaymentAccount(String id) async {
    try {
      final accounts = await getPaymentAccounts();
      return accounts.firstWhere((a) => a.id == id);
    } catch (e) {
      throw HavenoError('Payment account not found: $id');
    }
  }

  /// Get a payment account form for creating a new account.
  Future<PaymentAccountForm> getPaymentAccountForm(String paymentMethodId) async {
    try {
      final res = await _grpcCall('PaymentAccounts', 'GetPaymentAccountForm', {
        'paymentMethodId': paymentMethodId,
      });
      final form = res['form'];
      return _parsePaymentAccountForm(form);
    } catch (e) {
      throw HavenoError('Failed to get payment account form: $e');
    }
  }

  /// Validate a payment account form field.
  Future<void> validateFormField(String paymentMethodId, String fieldId, String value) async {
    try {
      await _grpcCall('PaymentAccounts', 'ValidateFormField', {
        'paymentMethodId': paymentMethodId,
        'fieldId': fieldId,
        'value': value,
      });
    } catch (e) {
      throw HavenoError('Form field validation failed: $e');
    }
  }

  /// Create a new payment account.
  Future<PaymentAccount> createPaymentAccount({
    required String paymentMethodId,
    required String accountName,
    String? address,
    String? extraInfo,
    List<String>? tradeCurrencies,
  }) async {
    try {
      final res = await _grpcCall('PaymentAccounts', 'CreatePaymentAccount', {
        'paymentMethodId': paymentMethodId,
        'accountName': accountName,
        if (address != null) 'address': address,
        if (extraInfo != null) 'extraInfo': extraInfo,
        if (tradeCurrencies != null) 'tradeCurrencies': tradeCurrencies,
      });
      final account = res['account'];
      if (account == null) throw HavenoError('No account returned');
      return PaymentAccount(
        id: account['id'] ?? '',
        paymentMethodId: account['paymentMethodId'] ?? paymentMethodId,
        accountName: account['accountName'] ?? accountName,
      );
    } catch (e) {
      throw HavenoError('Failed to create payment account: $e');
    }
  }

  /// Create a crypto payment account.
  Future<PaymentAccount> createCryptoPaymentAccount({
    required String accountName,
    required String assetCode,
    required String address,
    bool isInstant = false,
  }) async {
    try {
      final res = await _grpcCall('PaymentAccounts', 'CreateCryptoCurrencyPaymentAccount', {
        'accountName': accountName,
        'assetCode': assetCode,
        'address': address,
        'isInstant': isInstant,
      });
      final account = res['account'];
      return PaymentAccount(
        id: account['id'] ?? '',
        paymentMethodId: account['paymentMethodId'] ?? 'CRYPTO',
        accountName: account['accountName'] ?? accountName,
        address: address,
      );
    } catch (e) {
      throw HavenoError('Failed to create crypto payment account: $e');
    }
  }

  /// Delete a payment account.
  Future<void> deletePaymentAccount(String id) async {
    try {
      await _grpcCall('PaymentAccounts', 'DeletePaymentAccount', {'id': id});
    } catch (e) {
      throw HavenoError('Failed to delete payment account: $e');
    }
  }

  List<PaymentAccount> _parsePaymentAccounts(dynamic list) {
    if (list == null) return [];
    return (list as List).map((a) => PaymentAccount(
      id: a['id'] ?? '',
      paymentMethodId: a['paymentMethodId'] ?? '',
      accountName: a['accountName'] ?? '',
      address: a['address'],
      extraInfo: a['extraInfo'],
      tradeCurrencies: (a['tradeCurrencies'] as List?)?.cast<String>(),
      selectedTradeCurrencies: (a['selectedTradeCurrencies'] as List?)?.cast<String>(),
    )).toList();
  }

  PaymentAccountForm _parsePaymentAccountForm(dynamic form) {
    if (form == null) return const PaymentAccountForm(paymentMethodId: '');
    return PaymentAccountForm(
      paymentMethodId: form['paymentMethodId'] ?? '',
      fields: (form['fields'] as List?)?.map((f) => PaymentAccountFormField(
        id: f['id'] ?? '',
        value: f['value'] ?? '',
      )).toList() ?? [],
    );
  }

  // ── Offers ────────────────────────────────────────────────────────────────

  /// Get available offers.
  Future<List<OfferInfo>> getOffers(String currencyCode, {OfferDirection? direction}) async {
    try {
      final res = await _grpcCall('Offers', 'GetOffers', {
        'currencyCode': currencyCode,
        if (direction != null) 'direction': direction.name,
      });
      return _parseOfferList(res['offers']);
    } catch (e) {
      throw HavenoError('Failed to get offers: $e');
    }
  }

  /// Get my posted offers.
  Future<List<OfferInfo>> getMyOffers({String? currencyCode, OfferDirection? direction}) async {
    try {
      final res = await _grpcCall('Offers', 'GetMyOffers', {
        if (currencyCode != null) 'currencyCode': currencyCode,
        if (direction != null) 'direction': direction.name,
      });
      return _parseOfferList(res['offers']);
    } catch (e) {
      throw HavenoError('Failed to get my offers: $e');
    }
  }

  /// Get a specific posted offer by ID.
  Future<OfferInfo> getMyOffer(String offerId) async {
    try {
      final res = await _grpcCall('Offers', 'GetMyOffer', {'offerId': offerId});
      final offer = res['offer'];
      if (offer == null) throw HavenoError('Offer not found: $offerId');
      return _parseOffer(offer);
    } catch (e) {
      throw HavenoError('Failed to get offer: $e');
    }
  }

  /// Post (create) a new offer.
  Future<OfferInfo> postOffer(PostOfferConfig config) async {
    try {
      final res = await _grpcCall('Offers', 'PostOffer', config.toJson());
      final offer = res['offer'];
      if (offer == null) throw HavenoError('No offer returned');
      return _parseOffer(offer);
    } catch (e) {
      throw HavenoError('Failed to post offer: $e');
    }
  }

  /// Edit an existing offer.
  Future<OfferInfo> editOffer(EditOfferConfig config) async {
    try {
      final req = <String, dynamic>{'offerId': config.offerId};
      if (config.price != null) req['price'] = config.price;
      if (config.useMarketBasedPrice != null) req['useMarketBasedPrice'] = config.useMarketBasedPrice;
      if (config.percentageFromPrice != null) req['percentageFromPrice'] = config.percentageFromPrice;
      if (config.triggerPrice != null) req['triggerPrice'] = config.triggerPrice!.toString();
      if (config.isActivated != null) req['isActivated'] = config.isActivated;
      if (config.extraInfo != null) req['extraInfo'] = config.extraInfo;
      final res = await _grpcCall('Offers', 'EditOffer', req);
      final offer = res['offer'];
      if (offer == null) throw HavenoError('No offer returned');
      return _parseOffer(offer);
    } catch (e) {
      throw HavenoError('Failed to edit offer: $e');
    }
  }

  /// Deactivate an offer.
  Future<void> deactivateOffer(String offerId) async {
    try {
      await _grpcCall('Offers', 'DeactivateOffer', {'offerId': offerId});
    } catch (e) {
      throw HavenoError('Failed to deactivate offer: $e');
    }
  }

  /// Activate an offer.
  Future<void> activateOffer(String offerId) async {
    try {
      await _grpcCall('Offers', 'ActivateOffer', {'offerId': offerId});
    } catch (e) {
      throw HavenoError('Failed to activate offer: $e');
    }
  }

  /// Remove/cancel an offer.
  Future<void> removeOffer(String offerId) async {
    try {
      await _grpcCall('Offers', 'CancelOffer', {'offerId': offerId});
    } catch (e) {
      throw HavenoError('Failed to remove offer: $e');
    }
  }

  /// Take an offer, creating a trade.
  Future<TradeInfo> takeOffer(String offerId, {String? paymentAccountId, BigInt? amount, String? challenge}) async {
    try {
      final res = await _grpcCall('Trades', 'TakeOffer', {
        'offerId': offerId,
        if (paymentAccountId != null) 'paymentAccountId': paymentAccountId,
        if (amount != null) 'amount': amount.toString(),
        if (challenge != null) 'challenge': challenge,
      });
      final trade = res['trade'];
      if (trade == null) throw HavenoError('No trade returned');
      return _parseTrade(trade);
    } catch (e) {
      throw HavenoError('Failed to take offer: $e');
    }
  }

  List<OfferInfo> _parseOfferList(dynamic list) {
    if (list == null) return [];
    return (list as List).map((o) => _parseOffer(o)).toList();
  }

  OfferInfo _parseOffer(dynamic o) {
    return OfferInfo(
      id: o['id'] ?? '',
      direction: o['direction'] == 'buy' ? OfferDirection.buy : OfferDirection.sell,
      price: BigInt.tryParse(o['price']?.toString() ?? '0') ?? BigInt.zero,
      amount: BigInt.tryParse(o['amount']?.toString() ?? '0') ?? BigInt.zero,
      minAmount: BigInt.tryParse(o['minAmount']?.toString() ?? '0') ?? BigInt.zero,
      makerFeePct: double.tryParse(o['makerFeePct']?.toString() ?? '0') ?? 0,
      takerFeePct: double.tryParse(o['takerFeePct']?.toString() ?? '0') ?? 0,
      penaltyFeePct: double.tryParse(o['penaltyFeePct']?.toString() ?? '0') ?? 0,
      buyerSecurityDepositPct: double.tryParse(o['buyerSecurityDepositPct']?.toString() ?? '0') ?? 0,
      sellerSecurityDepositPct: double.tryParse(o['sellerSecurityDepositPct']?.toString() ?? '0') ?? 0,
      volume: BigInt.tryParse(o['volume']?.toString() ?? '0') ?? BigInt.zero,
      minVolume: BigInt.tryParse(o['minVolume']?.toString() ?? '0') ?? BigInt.zero,
      triggerPrice: o['triggerPrice'] != null ? BigInt.tryParse(o['triggerPrice'].toString()) : null,
      paymentAccountId: o['paymentAccountId'] ?? '',
      paymentMethodId: o['paymentMethodId'] ?? '',
      baseCurrencyCode: o['baseCurrencyCode'] ?? '',
      counterCurrencyCode: o['counterCurrencyCode'] ?? '',
      date: BigInt.tryParse(o['date']?.toString() ?? '0') ?? BigInt.zero,
      state: o['state'] ?? '',
      isActivated: o['isActivated'] == true,
      isMyOffer: o['isMyOffer'] == true,
      ownerNodeAddress: o['ownerNodeAddress'],
      versionNr: int.tryParse(o['versionNr']?.toString() ?? '0') ?? 0,
      protocolVersion: int.tryParse(o['protocolVersion']?.toString() ?? '0') ?? 0,
      isPrivateOffer: o['isPrivateOffer'] == true,
      challenge: o['challenge'],
      extraInfo: o['extraInfo'],
      acceptedCountryCodesList: (o['acceptedCountryCodesList'] as List?)?.cast<String>() ?? [],
      city: o['city'],
    );
  }

  // ── Trades ────────────────────────────────────────────────────────────────

  /// Get a trade by ID.
  Future<TradeInfo> getTrade(String tradeId) async {
    try {
      final res = await _grpcCall('Trades', 'GetTrade', {'tradeId': tradeId});
      final trade = res['trade'];
      if (trade == null) throw HavenoError('Trade not found: $tradeId');
      return _parseTrade(trade);
    } catch (e) {
      throw HavenoError('Failed to get trade: $e');
    }
  }

  /// Get trade statistics.
  Future<List<TradeStatistics3>> getTradeStatistics() async {
    try {
      final res = await _grpcCall('GetTradeStatistics', 'GetTradeStatistics', {});
      final list = (res['statistics'] as List?) ?? [];
      return list.map((s) => TradeStatistics3(
        price: double.tryParse(s['price']?.toString() ?? '0') ?? 0,
        amount: BigInt.tryParse(s['amount']?.toString() ?? '0') ?? BigInt.zero,
        date: BigInt.tryParse(s['date']?.toString() ?? '0') ?? BigInt.zero,
        currency: s['currency'] ?? '',
      )).toList();
    } catch (e) {
      throw HavenoError('Failed to get trade statistics: $e');
    }
  }

  /// Get all trades.
  Future<List<TradeInfo>> getTrades({TradeCategory? category}) async {
    try {
      final res = await _grpcCall('Trades', 'GetTrades', {
        if (category != null) 'category': category.name,
      });
      return _parseTradeList(res['trades']);
    } catch (e) {
      throw HavenoError('Failed to get trades: $e');
    }
  }

  /// Confirm payment sent.
  Future<void> confirmPaymentSent(String tradeId) async {
    try {
      await _grpcCall('Trades', 'ConfirmPaymentSent', {'tradeId': tradeId});
    } catch (e) {
      throw HavenoError('Failed to confirm payment sent: $e');
    }
  }

  /// Confirm payment received.
  Future<void> confirmPaymentReceived(String tradeId) async {
    try {
      await _grpcCall('Trades', 'ConfirmPaymentReceived', {'tradeId': tradeId});
    } catch (e) {
      throw HavenoError('Failed to confirm payment received: $e');
    }
  }

  /// Complete a trade.
  Future<void> completeTrade(String tradeId) async {
    try {
      await _grpcCall('Trades', 'CompleteTrade', {'tradeId': tradeId});
    } catch (e) {
      throw HavenoError('Failed to complete trade: $e');
    }
  }

  /// Get chat messages for a trade.
  Future<List<ChatMessage>> getChatMessages(String tradeId) async {
    try {
      final res = await _grpcCall('Trades', 'GetChatMessages', {'tradeId': tradeId});
      final list = (res['messages'] as List?) ?? [];
      return list.map((m) => ChatMessage(
        tradeId: m['tradeId'] ?? tradeId,
        traderId: int.tryParse(m['traderId']?.toString() ?? '0') ?? 0,
        message: m['message'] ?? '',
        date: BigInt.tryParse(m['date']?.toString() ?? '0') ?? BigInt.zero,
        isSystemMessage: m['isSystemMessage'] == true,
      )).toList();
    } catch (e) {
      throw HavenoError('Failed to get chat messages: $e');
    }
  }

  /// Send a chat message in a trade.
  Future<void> sendChatMessage(String tradeId, String message) async {
    try {
      await _grpcCall('Trades', 'SendChatMessage', {
        'tradeId': tradeId, 'message': message,
      });
    } catch (e) {
      throw HavenoError('Failed to send chat message: $e');
    }
  }

  List<TradeInfo> _parseTradeList(dynamic list) {
    if (list == null) return [];
    return (list as List).map((t) => _parseTrade(t)).toList();
  }

  TradeInfo _parseTrade(dynamic t) {
    return TradeInfo(
      offer: _parseOffer(t['offer'] ?? {}),
      tradeId: t['tradeId'] ?? '',
      shortId: t['shortId'] ?? '',
      date: BigInt.tryParse(t['date']?.toString() ?? '0') ?? BigInt.zero,
      role: t['role'] ?? '',
      amount: BigInt.tryParse(t['amount']?.toString() ?? '0') ?? BigInt.zero,
      makerFee: BigInt.tryParse(t['makerFee']?.toString() ?? '0') ?? BigInt.zero,
      takerFee: BigInt.tryParse(t['takerFee']?.toString() ?? '0') ?? BigInt.zero,
      buyerSecurityDeposit: BigInt.tryParse(t['buyerSecurityDeposit']?.toString() ?? '0') ?? BigInt.zero,
      sellerSecurityDeposit: BigInt.tryParse(t['sellerSecurityDeposit']?.toString() ?? '0') ?? BigInt.zero,
      buyerDepositTxFee: BigInt.tryParse(t['buyerDepositTxFee']?.toString() ?? '0') ?? BigInt.zero,
      sellerDepositTxFee: BigInt.tryParse(t['sellerDepositTxFee']?.toString() ?? '0') ?? BigInt.zero,
      buyerPayoutTxFee: BigInt.tryParse(t['buyerPayoutTxFee']?.toString() ?? '0') ?? BigInt.zero,
      sellerPayoutTxFee: BigInt.tryParse(t['sellerPayoutTxFee']?.toString() ?? '0') ?? BigInt.zero,
      buyerPayoutAmount: BigInt.tryParse(t['buyerPayoutAmount']?.toString() ?? '0') ?? BigInt.zero,
      sellerPayoutAmount: BigInt.tryParse(t['sellerPayoutAmount']?.toString() ?? '0') ?? BigInt.zero,
      price: BigInt.tryParse(t['price']?.toString() ?? '0') ?? BigInt.zero,
      arbitratorNodeAddress: t['arbitratorNodeAddress'],
      tradePeerNodeAddress: t['tradePeerNodeAddress'],
      state: t['state'] ?? '',
      phase: t['phase'] ?? '',
      periodState: t['periodState'] ?? '',
      payoutState: t['payoutState'],
      disputeState: t['disputeState'],
      isDepositsPublished: t['isDepositsPublished'] == true,
      isDepositsConfirmed: t['isDepositsConfirmed'] == true,
      isDepositsUnlocked: t['isDepositsUnlocked'] == true,
      isDepositsFinalized: t['isDepositsFinalized'] == true,
      isPaymentSent: t['isPaymentSent'] == true,
      isPaymentReceived: t['isPaymentReceived'] == true,
      isPayoutPublished: t['isPayoutPublished'] == true,
      isPayoutConfirmed: t['isPayoutConfirmed'] == true,
      isPayoutUnlocked: t['isPayoutUnlocked'] == true,
      isPayoutFinalized: t['isPayoutFinalized'] == true,
      isCompleted: t['isCompleted'] == true,
      contractAsJson: t['contractAsJson'],
      tradeVolume: t['tradeVolume'] != null ? BigInt.tryParse(t['tradeVolume'].toString()) : null,
      makerDepositTxId: t['makerDepositTxId'],
      takerDepositTxId: t['takerDepositTxId'],
      payoutTxId: t['payoutTxId'],
      startTime: t['startTime'] != null ? BigInt.tryParse(t['startTime'].toString()) : null,
      maxDurationMs: t['maxDurationMs'] != null ? BigInt.tryParse(t['maxDurationMs'].toString()) : null,
      deadlineTime: t['deadlineTime'] != null ? BigInt.tryParse(t['deadlineTime'].toString()) : null,
    );
  }

  // ── Disputes ──────────────────────────────────────────────────────────────

  /// Get a dispute.
  Future<Dispute> getDispute(String tradeId) async {
    try {
      final res = await _grpcCall('Disputes', 'GetDispute', {'tradeId': tradeId});
      final dispute = res['dispute'];
      if (dispute == null) throw HavenoError('Dispute not found');
      return _parseDispute(dispute);
    } catch (e) {
      throw HavenoError('Failed to get dispute: $e');
    }
  }

  /// Get all disputes.
  Future<List<Dispute>> getDisputes() async {
    try {
      final res = await _grpcCall('Disputes', 'GetDisputes', {});
      final list = (res['disputes'] as List?) ?? [];
      return list.map((d) => _parseDispute(d)).toList();
    } catch (e) {
      throw HavenoError('Failed to get disputes: $e');
    }
  }

  /// Open a dispute for a trade.
  Future<void> openDispute(String tradeId) async {
    try {
      await _grpcCall('Disputes', 'OpenDispute', {'tradeId': tradeId});
    } catch (e) {
      throw HavenoError('Failed to open dispute: $e');
    }
  }

  /// Resolve a dispute.
  Future<void> resolveDispute(
    String tradeId, int winner, int reason, String summary, {BigInt? customPayoutAmount}) async {
    try {
      await _grpcCall('Disputes', 'ResolveDispute', {
        'tradeId': tradeId,
        'winner': winner,
        'reason': reason,
        'summaryNotes': summary,
        if (customPayoutAmount != null) 'customPayoutAmount': customPayoutAmount.toString(),
      });
    } catch (e) {
      throw HavenoError('Failed to resolve dispute: $e');
    }
  }

  /// Send a chat message in a dispute.
  Future<void> sendDisputeChatMessage(String disputeId, String message) async {
    try {
      await _grpcCall('Disputes', 'SendDisputeChatMessage', {
        'disputeId': disputeId, 'message': message,
      });
    } catch (e) {
      throw HavenoError('Failed to send dispute message: $e');
    }
  }

  Dispute _parseDispute(dynamic d) {
    return Dispute(
      tradeId: d['tradeId'] ?? '',
      disputeResult: d['disputeResult'] != null ? DisputeResult(
        winner: int.tryParse(d['disputeResult']['winner']?.toString() ?? '0') ?? 0,
        reason: int.tryParse(d['disputeResult']['reason']?.toString() ?? '0') ?? 0,
        summaryNotes: d['disputeResult']['summaryNotes'] ?? '',
        customPayoutAmount: d['disputeResult']['customPayoutAmount'] != null
          ? BigInt.tryParse(d['disputeResult']['customPayoutAmount'].toString())
          : null,
      ) : null,
      isClosed: d['isClosed'] == true,
      openingDate: BigInt.tryParse(d['openingDate']?.toString() ?? '0') ?? BigInt.zero,
    );
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  /// Disconnect from the Haveno daemon.
  Future<void> disconnect() async {
    _stopNotificationListener();
    _keepAliveLooper?.stop();
    _connected = false;
  }

  /// Send a shutdown command to the Haveno daemon server.
  Future<void> shutdownServer() async {
    try {
      await _grpcCall('ShutdownServer', 'Stop', {});
    } catch (e) {
      throw HavenoError('Failed to shut down server: $e');
    }
  }
}
