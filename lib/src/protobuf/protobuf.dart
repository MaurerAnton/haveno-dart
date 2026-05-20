/// Protobuf message type definitions for Haveno gRPC API.
///
/// These match the proto definitions in haveno/proto/src/main/proto/grpc.proto
/// and haveno/proto/src/main/proto/pb.proto.
///
/// When protoc-gen-dart is available, run:
///   protoc --dart_out=grpc:lib/src/protobuf/ grpc.proto pb.proto
/// to generate full Dart stubs.

// ── Enums ────────────────────────────────────────────────────────────────────

enum OfferDirection { undefined, buy, sell }

enum AvailabilityResult {
  pbError, unknownFailure, available, offerTaken, priceOutOfTolerance,
  marketPriceNotAvailable, noArbitrators, noMediators, userIgnored,
  missingMandatoryCapability, noRefundAgents, unconfTxLimitHit,
  makerDeniedApiUser, priceCheckFailed, makerDeniedTaker
}

enum NotificationType { error, appInitialized, keepAlive, tradeUpdate, chatMessage }

enum OnlineStatus { unknown, online, offline }

enum AuthenticationStatus { noAuthentication, authenticated, notAuthenticated }

enum TradeCategory { open, closed, failed }

// ── Config interfaces ───────────────────────────────────────────────────────

class PostOfferConfig {
  String currencyCode;
  OfferDirection direction;
  BigInt? amount;          // in atomic units
  BigInt? minAmount;
  String paymentAccountId;
  String paymentMethodId;
  double? price;
  double? premium;         // percentage
  bool useMarketBasedPrice;
  double? percentageFromPrice;
  double? triggerPrice;
  bool? isActivated;
  String? extraInfo;
  List<String>? acceptedCountryCodes;
  String? city;

  PostOfferConfig({
    required this.currencyCode,
    required this.direction,
    this.amount,
    this.minAmount,
    required this.paymentAccountId,
    required this.paymentMethodId,
    this.price,
    this.premium,
    this.useMarketBasedPrice = false,
    this.percentageFromPrice,
    this.triggerPrice,
    this.isActivated,
    this.extraInfo,
    this.acceptedCountryCodes,
    this.city,
  });

  Map<String, dynamic> toJson() {
    final m = <String, dynamic>{
      'currencyCode': currencyCode,
      'direction': direction.name,
      'paymentAccountId': paymentAccountId,
      'paymentMethodId': paymentMethodId,
      'useMarketBasedPrice': useMarketBasedPrice,
    };
    if (amount != null) m['amount'] = amount!.toString();
    if (minAmount != null) m['minAmount'] = minAmount!.toString();
    if (price != null) m['price'] = price;
    if (premium != null) m['premium'] = premium;
    if (percentageFromPrice != null) m['percentageFromPrice'] = percentageFromPrice;
    if (triggerPrice != null) m['triggerPrice'] = triggerPrice;
    if (isActivated != null) m['isActivated'] = isActivated;
    if (extraInfo != null) m['extraInfo'] = extraInfo;
    if (acceptedCountryCodes != null) m['acceptedCountryCodes'] = acceptedCountryCodes;
    if (city != null) m['city'] = city;
    return m;
  }
}

class EditOfferConfig {
  final String offerId;
  final BigInt? amount;
  final BigInt? minAmount;
  final double? price;
  final double? premium;
  final bool? useMarketBasedPrice;
  final double? percentageFromPrice;
  final double? triggerPrice;
  final bool? isActivated;
  final String? extraInfo;

  const EditOfferConfig({
    required this.offerId,
    this.amount,
    this.minAmount,
    this.price,
    this.premium,
    this.useMarketBasedPrice,
    this.percentageFromPrice,
    this.triggerPrice,
    this.isActivated,
    this.extraInfo,
  });
}

// ── Data model classes ──────────────────────────────────────────────────────

class XmrDestination {
  final String address;
  final BigInt amount;
  const XmrDestination({required this.address, required this.amount});
}

class XmrIncomingTransfer {
  final BigInt amount;
  final int accountIndex;
  final int subaddressIndex;
  final String address;
  final int numSuggestedConfirmations;
  const XmrIncomingTransfer({
    required this.amount,
    required this.accountIndex,
    required this.subaddressIndex,
    required this.address,
    required this.numSuggestedConfirmations,
  });
}

class XmrOutgoingTransfer {
  final BigInt amount;
  final int accountIndex;
  final List<int> subaddressIndices;
  final List<XmrDestination> destinations;
  const XmrOutgoingTransfer({
    required this.amount,
    required this.accountIndex,
    required this.subaddressIndices,
    required this.destinations,
  });
}

class XmrTx {
  final String hash;
  final BigInt fee;
  final bool isConfirmed;
  final bool isLocked;
  final BigInt height;
  final BigInt timestamp;
  final List<XmrIncomingTransfer> incomingTransfers;
  final XmrOutgoingTransfer? outgoingTransfer;
  final String? metadata;
  const XmrTx({
    required this.hash,
    required this.fee,
    required this.isConfirmed,
    required this.isLocked,
    required this.height,
    required this.timestamp,
    this.incomingTransfers = const [],
    this.outgoingTransfer,
    this.metadata,
  });
}

class XmrBalanceInfo {
  final BigInt balance;
  final BigInt availableBalance;
  final BigInt pendingBalance;
  final BigInt reservedOfferBalance;
  final BigInt reservedTradeBalance;
  const XmrBalanceInfo({
    required this.balance,
    required this.availableBalance,
    required this.pendingBalance,
    required this.reservedOfferBalance,
    required this.reservedTradeBalance,
  });
}

class BalancesInfo {
  final XmrBalanceInfo xmr;
  const BalancesInfo({required this.xmr});
}

class UrlConnection {
  final String url;
  final String? username;
  final String? password;
  final int priority;
  final OnlineStatus onlineStatus;
  final AuthenticationStatus authenticationStatus;
  const UrlConnection({
    required this.url,
    this.username,
    this.password,
    this.priority = 0,
    this.onlineStatus = OnlineStatus.unknown,
    this.authenticationStatus = AuthenticationStatus.noAuthentication,
  });
}

class XmrNodeSettings {
  final String blockchainPath;
  final List<String> startupFlags;
  const XmrNodeSettings({
    required this.blockchainPath,
    this.startupFlags = const [],
  });
}

class OfferInfo {
  final String id;
  final OfferDirection direction;
  final BigInt price;
  final BigInt amount;
  final BigInt minAmount;
  final double makerFeePct;
  final double takerFeePct;
  final double penaltyFeePct;
  final double buyerSecurityDepositPct;
  final double sellerSecurityDepositPct;
  final BigInt volume;
  final BigInt minVolume;
  final BigInt? triggerPrice;
  final String paymentAccountId;
  final String paymentMethodId;
  final String baseCurrencyCode;
  final String counterCurrencyCode;
  final BigInt date;
  final String state;
  final bool isActivated;
  final bool isMyOffer;
  final String? ownerNodeAddress;
  final int versionNr;
  final int protocolVersion;
  final bool isPrivateOffer;
  final String? challenge;
  final String? extraInfo;
  final List<String> acceptedCountryCodesList;
  final String? city;

  const OfferInfo({
    required this.id,
    required this.direction,
    required this.price,
    required this.amount,
    required this.minAmount,
    required this.makerFeePct,
    required this.takerFeePct,
    required this.penaltyFeePct,
    required this.buyerSecurityDepositPct,
    required this.sellerSecurityDepositPct,
    required this.volume,
    required this.minVolume,
    this.triggerPrice,
    required this.paymentAccountId,
    required this.paymentMethodId,
    required this.baseCurrencyCode,
    required this.counterCurrencyCode,
    required this.date,
    required this.state,
    required this.isActivated,
    required this.isMyOffer,
    this.ownerNodeAddress,
    this.versionNr = 0,
    this.protocolVersion = 0,
    this.isPrivateOffer = false,
    this.challenge,
    this.extraInfo,
    this.acceptedCountryCodesList = const [],
    this.city,
  });
}

class ContractInfo {
  final String? json;
  const ContractInfo({this.json});
}

class TradeInfo {
  final OfferInfo offer;
  final String tradeId;
  final String shortId;
  final BigInt date;
  final String role;
  final BigInt amount;
  final BigInt makerFee;
  final BigInt takerFee;
  final BigInt buyerSecurityDeposit;
  final BigInt sellerSecurityDeposit;
  final BigInt buyerDepositTxFee;
  final BigInt sellerDepositTxFee;
  final BigInt buyerPayoutTxFee;
  final BigInt sellerPayoutTxFee;
  final BigInt buyerPayoutAmount;
  final BigInt sellerPayoutAmount;
  final BigInt price;
  final String? arbitratorNodeAddress;
  final String? tradePeerNodeAddress;
  final String state;
  final String phase;
  final String periodState;
  final String? payoutState;
  final String? disputeState;
  final bool isDepositsPublished;
  final bool isDepositsConfirmed;
  final bool isDepositsUnlocked;
  final bool isDepositsFinalized;
  final bool isPaymentSent;
  final bool isPaymentReceived;
  final bool isPayoutPublished;
  final bool isPayoutConfirmed;
  final bool isPayoutUnlocked;
  final bool isPayoutFinalized;
  final bool isCompleted;
  final String? contractAsJson;
  final ContractInfo? contract;
  final BigInt? tradeVolume;
  final String? makerDepositTxId;
  final String? takerDepositTxId;
  final String? payoutTxId;
  final BigInt? startTime;
  final BigInt? maxDurationMs;
  final BigInt? deadlineTime;

  const TradeInfo({
    required this.offer,
    required this.tradeId,
    required this.shortId,
    required this.date,
    required this.role,
    required this.amount,
    required this.makerFee,
    required this.takerFee,
    required this.buyerSecurityDeposit,
    required this.sellerSecurityDeposit,
    required this.buyerDepositTxFee,
    required this.sellerDepositTxFee,
    required this.buyerPayoutTxFee,
    required this.sellerPayoutTxFee,
    required this.buyerPayoutAmount,
    required this.sellerPayoutAmount,
    required this.price,
    this.arbitratorNodeAddress,
    this.tradePeerNodeAddress,
    required this.state,
    required this.phase,
    required this.periodState,
    this.payoutState,
    this.disputeState,
    this.isDepositsPublished = false,
    this.isDepositsConfirmed = false,
    this.isDepositsUnlocked = false,
    this.isDepositsFinalized = false,
    this.isPaymentSent = false,
    this.isPaymentReceived = false,
    this.isPayoutPublished = false,
    this.isPayoutConfirmed = false,
    this.isPayoutUnlocked = false,
    this.isPayoutFinalized = false,
    this.isCompleted = false,
    this.contractAsJson,
    this.contract,
    this.tradeVolume,
    this.makerDepositTxId,
    this.takerDepositTxId,
    this.payoutTxId,
    this.startTime,
    this.maxDurationMs,
    this.deadlineTime,
  });
}

class MarketPriceInfo {
  final String currencyCode;
  final double price;
  const MarketPriceInfo({required this.currencyCode, required this.price});
}

class MarketDepthInfo {
  final String currencyCode;
  final List<double> buyPrices;
  final List<BigInt> buyDepths;
  final List<double> sellPrices;
  final List<BigInt> sellDepths;
  const MarketDepthInfo({
    required this.currencyCode,
    this.buyPrices = const [],
    this.buyDepths = const [],
    this.sellPrices = const [],
    this.sellDepths = const [],
  });
}

class PaymentMethod {
  final String id;
  final List<String> supportedAssetCodes;
  const PaymentMethod({required this.id, this.supportedAssetCodes = const []});
}

class PaymentAccountFormField {
  final String id;
  final String value;
  const PaymentAccountFormField({required this.id, this.value = ''});
}

class PaymentAccountForm {
  final String paymentMethodId;
  final List<PaymentAccountFormField> fields;
  const PaymentAccountForm({
    required this.paymentMethodId,
    this.fields = const [],
  });
}

class PaymentAccount {
  final String id;
  final String paymentMethodId;
  final String accountName;
  final String? address;
  final String? extraInfo;
  final List<String>? tradeCurrencies;
  final List<String>? selectedTradeCurrencies;
  const PaymentAccount({
    required this.id,
    required this.paymentMethodId,
    required this.accountName,
    this.address,
    this.extraInfo,
    this.tradeCurrencies,
    this.selectedTradeCurrencies,
  });
}

class DisputeResult {
  final int winner;
  final int reason;
  final String summaryNotes;
  final BigInt? customPayoutAmount;
  const DisputeResult({
    required this.winner,
    required this.reason,
    required this.summaryNotes,
    this.customPayoutAmount,
  });
}

class Dispute {
  final String tradeId;
  final DisputeResult? disputeResult;
  final bool isClosed;
  final BigInt openingDate;
  const Dispute({
    required this.tradeId,
    this.disputeResult,
    this.isClosed = false,
    required this.openingDate,
  });
}

class ChatMessage {
  final String tradeId;
  final int traderId;
  final String message;
  final BigInt date;
  final bool isSystemMessage;
  const ChatMessage({
    required this.tradeId,
    required this.traderId,
    required this.message,
    required this.date,
    this.isSystemMessage = false,
  });
}

class TradeStatistics3 {
  final double price;
  final BigInt amount;
  final BigInt date;
  final String currency;
  const TradeStatistics3({
    required this.price,
    required this.amount,
    required this.date,
    required this.currency,
  });
}

class NotificationMessage {
  final NotificationType type;
  final String? message;
  final String? tradeId;
  final BigInt timestamp;
  const NotificationMessage({
    required this.type,
    this.message,
    this.tradeId,
    this.timestamp = BigInt.zero,
  });
}

// ── Request / Reply message classes ─────────────────────────────────────────

// Account
class GetVersionRequest { const GetVersionRequest(); }
class GetVersionReply { final String version; const GetVersionReply({required this.version}); }
class AccountExistsRequest { const AccountExistsRequest(); }
class AccountExistsReply { final bool accountExists; const AccountExistsReply({required this.accountExists}); }
class IsAccountOpenRequest { const IsAccountOpenRequest(); }
class IsAccountOpenReply { final bool isAccountOpen; const IsAccountOpenReply({required this.isAccountOpen}); }
class CreateAccountRequest { final String password; const CreateAccountRequest({required this.password}); }
class OpenAccountRequest { final String password; const OpenAccountRequest({required this.password}); }
class IsAppInitializedRequest { const IsAppInitializedRequest(); }
class IsAppInitializedReply { final bool isAppInitialized; const IsAppInitializedReply({required this.isAppInitialized}); }
class ChangePasswordRequest { final String oldPassword; final String newPassword; const ChangePasswordRequest({required this.oldPassword, required this.newPassword}); }

// Disputes
class GetDisputesRequest { const GetDisputesRequest(); }
class GetDisputesReply { final List<Dispute> disputes; const GetDisputesReply({this.disputes = const []}); }
class GetDisputeRequest { final String tradeId; const GetDisputeRequest({required this.tradeId}); }
class GetDisputeReply { final Dispute? dispute; const GetDisputeReply({this.dispute}); }
class OpenDisputeRequest { final String tradeId; const OpenDisputeRequest({required this.tradeId}); }
class ResolveDisputeRequest {
  final String tradeId; final int winner; final int reason;
  final String summaryNotes; final BigInt? customPayoutAmount;
  const ResolveDisputeRequest({required this.tradeId, required this.winner, required this.reason, required this.summaryNotes, this.customPayoutAmount});
}
class SendDisputeChatMessageRequest { final String disputeId; final String message; const SendDisputeChatMessageRequest({required this.disputeId, required this.message}); }
class RegisterDisputeAgentRequest { final String disputeAgentType; final String registrationKey; const RegisterDisputeAgentRequest({required this.disputeAgentType, required this.registrationKey}); }
class UnregisterDisputeAgentRequest { final String disputeAgentType; const UnregisterDisputeAgentRequest({required this.disputeAgentType}); }

// XMR Connections
class AddConnectionRequest { final String url; final String? username; final String? password; const AddConnectionRequest({required this.url, this.username, this.password}); }
class RemoveConnectionRequest { final String url; const RemoveConnectionRequest({required this.url}); }
class GetConnectionRequest { const GetConnectionRequest(); }
class GetConnectionReply { final UrlConnection? connection; const GetConnectionReply({this.connection}); }
class GetConnectionsRequest { const GetConnectionsRequest(); }
class GetConnectionsReply { final List<UrlConnection> connections; const GetConnectionsReply({this.connections = const []}); }
class SetConnectionRequest { final String? url; final String? username; final String? password; const SetConnectionRequest({this.url, this.username, this.password}); }
class CheckConnectionRequest { final String url; const CheckConnectionRequest({required this.url}); }
class CheckConnectionReply { final UrlConnection? connection; const CheckConnectionReply({this.connection}); }
class GetBestConnectionRequest { const GetBestConnectionRequest(); }
class GetBestConnectionReply { final UrlConnection? connection; const GetBestConnectionReply({this.connection}); }
class SetAutoSwitchRequest { final bool autoSwitch; const SetAutoSwitchRequest({required this.autoSwitch}); }
class GetAutoSwitchRequest { const GetAutoSwitchRequest(); }
class GetAutoSwitchReply { final bool autoSwitch; const GetAutoSwitchReply({required this.autoSwitch}); }

// XMR Node
class IsXmrNodeOnlineRequest { const IsXmrNodeOnlineRequest(); }
class IsXmrNodeOnlineReply { final bool isOnline; const IsXmrNodeOnlineReply({required this.isOnline}); }
class GetXmrNodeSettingsRequest { const GetXmrNodeSettingsRequest(); }
class GetXmrNodeSettingsReply { final XmrNodeSettings? settings; const GetXmrNodeSettingsReply({this.settings}); }
class StartXmrNodeRequest { final XmrNodeSettings? settings; const StartXmrNodeRequest({this.settings}); }
class StopXmrNodeRequest { const StopXmrNodeRequest(); }

// Notifications
class RegisterNotificationListenerRequest { const RegisterNotificationListenerRequest(); }
class SendNotificationRequest { final NotificationMessage notification; const SendNotificationRequest({required this.notification}); }

// Offers
class GetOffersRequest { final String currencyCode; final OfferDirection? direction; const GetOffersRequest({required this.currencyCode, this.direction}); }
class GetOffersReply { final List<OfferInfo> offers; const GetOffersReply({this.offers = const []}); }
class GetMyOffersRequest { final String? currencyCode; final OfferDirection? direction; const GetMyOffersRequest({this.currencyCode, this.direction}); }
class GetMyOffersReply { final List<OfferInfo> offers; const GetMyOffersReply({this.offers = const []}); }
class GetMyOfferRequest { final String offerId; const GetMyOfferRequest({required this.offerId}); }
class GetMyOfferReply { final OfferInfo? offer; const GetMyOfferReply({this.offer}); }
class PostOfferRequest {
  final String currencyCode; final OfferDirection direction; final BigInt amount; final BigInt? minAmount;
  final String paymentAccountId; final String paymentMethodId; final double price; final bool useMarketBasedPrice;
  final double percentageFromPrice; final BigInt? triggerPrice; final String? extraInfo;
  const PostOfferRequest({required this.currencyCode, required this.direction, required this.amount,
    this.minAmount, required this.paymentAccountId, required this.paymentMethodId, required this.price,
    this.useMarketBasedPrice = false, this.percentageFromPrice = 0, this.triggerPrice, this.extraInfo});
}
class PostOfferReply { final OfferInfo? offer; const PostOfferReply({this.offer}); }
class EditOfferRequest { final String offerId; final double? price; final bool? useMarketBasedPrice; final double? percentageFromPrice; final BigInt? triggerPrice; final bool? isActivated; final String? extraInfo; const EditOfferRequest({required this.offerId, this.price, this.useMarketBasedPrice, this.percentageFromPrice, this.triggerPrice, this.isActivated, this.extraInfo}); }
class EditOfferReply { const EditOfferReply(); }
class DeactivateOfferRequest { final String offerId; const DeactivateOfferRequest({required this.offerId}); }
class ActivateOfferRequest { final String offerId; const ActivateOfferRequest({required this.offerId}); }
class CancelOfferRequest { final String offerId; const CancelOfferRequest({required this.offerId}); }
class TakeOfferRequest { final String offerId; final String? paymentAccountId; final BigInt? amount; final String? challenge; const TakeOfferRequest({required this.offerId, this.paymentAccountId, this.amount, this.challenge}); }
class TakeOfferReply { final TradeInfo? trade; const TakeOfferReply({this.trade}); }

// Trades
class GetTradeRequest { final String tradeId; const GetTradeRequest({required this.tradeId}); }
class GetTradeReply { final TradeInfo? trade; const GetTradeReply({this.trade}); }
class GetTradesRequest { final TradeCategory? category; const GetTradesRequest({this.category}); }
class GetTradesReply { final List<TradeInfo> trades; const GetTradesReply({this.trades = const []}); }
class ConfirmPaymentSentRequest { final String tradeId; const ConfirmPaymentSentRequest({required this.tradeId}); }
class ConfirmPaymentReceivedRequest { final String tradeId; const ConfirmPaymentReceivedRequest({required this.tradeId}); }
class CompleteTradeRequest { final String tradeId; const CompleteTradeRequest({required this.tradeId}); }
class GetChatMessagesRequest { final String tradeId; const GetChatMessagesRequest({required this.tradeId}); }
class GetChatMessagesReply { final List<ChatMessage> messages; const GetChatMessagesReply({this.messages = const []}); }
class SendChatMessageRequest { final String tradeId; final String message; const SendChatMessageRequest({required this.tradeId, required this.message}); }

// Payment accounts
class CreatePaymentAccountRequest { final String paymentMethodId; final String accountName; final String? address; final String? extraInfo; final List<String>? tradeCurrencies; const CreatePaymentAccountRequest({required this.paymentMethodId, required this.accountName, this.address, this.extraInfo, this.tradeCurrencies}); }
class CreatePaymentAccountReply { final PaymentAccount? account; const CreatePaymentAccountReply({this.account}); }
class GetPaymentAccountsRequest { const GetPaymentAccountsRequest(); }
class GetPaymentAccountsReply { final List<PaymentAccount> accounts; const GetPaymentAccountsReply({this.accounts = const []}); }
class GetPaymentMethodsRequest { final String? currencyCode; const GetPaymentMethodsRequest({this.currencyCode}); }
class GetPaymentMethodsReply { final List<PaymentMethod> methods; const GetPaymentMethodsReply({this.methods = const []}); }
class GetPaymentAccountFormRequest { final String paymentMethodId; const GetPaymentAccountFormRequest({required this.paymentMethodId}); }
class GetPaymentAccountFormReply { final PaymentAccountForm? form; const GetPaymentAccountFormReply({this.form}); }
class CreateCryptoPaymentAccountRequest { final String accountName; final String assetCode; final String address; final bool isInstant; const CreateCryptoPaymentAccountRequest({required this.accountName, required this.assetCode, required this.address, this.isInstant = false}); }
class ValidateFormFieldRequest { final String paymentMethodId; final String fieldId; final String value; const ValidateFormFieldRequest({required this.paymentMethodId, required this.fieldId, required this.value}); }

// Wallet
class GetBalancesRequest { const GetBalancesRequest(); }
class GetBalancesReply { final XmrBalanceInfo? balances; const GetBalancesReply({this.balances}); }
class GetXmrSeedRequest { const GetXmrSeedRequest(); }
class GetXmrSeedReply { final String seed; const GetXmrSeedReply({required this.seed}); }
class GetXmrPrimaryAddressRequest { const GetXmrPrimaryAddressRequest(); }
class GetXmrPrimaryAddressReply { final String address; const GetXmrPrimaryAddressReply({required this.address}); }
class GetXmrNewSubaddressRequest { const GetXmrNewSubaddressRequest(); }
class GetXmrNewSubaddressReply { final String address; const GetXmrNewSubaddressReply({required this.address}); }
class GetXmrTxsRequest { const GetXmrTxsRequest(); }
class GetXmrTxsReply { final List<XmrTx> txs; const GetXmrTxsReply({this.txs = const []}); }
class CreateXmrTxRequest { final List<XmrDestination> destinations; const CreateXmrTxRequest({required this.destinations}); }
class CreateXmrTxReply { final XmrTx? tx; const CreateXmrTxReply({this.tx}); }
class CreateXmrSweepTxsRequest { final String address; const CreateXmrSweepTxsRequest({required this.address}); }
class CreateXmrSweepTxsReply { final List<XmrTx> txs; const CreateXmrSweepTxsReply({this.txs = const []}); }
class RelayXmrTxsRequest { final List<String> metadata; const RelayXmrTxsRequest({this.metadata = const []}); }
class RelayXmrTxsReply { final List<String> txHashes; const RelayXmrTxsReply({this.txHashes = const []}); }
class GetHeightRequest { const GetHeightRequest(); }
class GetHeightReply { final BigInt height; const GetHeightReply({required this.height}); }

// Market
class MarketPriceRequest { final String currencyCode; const MarketPriceRequest({required this.currencyCode}); }
class MarketPriceReply { final double? price; const MarketPriceReply({this.price}); }
class MarketPricesRequest { const MarketPricesRequest(); }
class MarketPricesReply { final List<MarketPriceInfo> prices; const MarketPricesReply({this.prices = const []}); }
class MarketDepthRequest { final String currencyCode; const MarketDepthRequest({required this.currencyCode}); }
class MarketDepthReply { final MarketDepthInfo? depth; const MarketDepthReply({this.depth}); }

// Trade Statistics
class GetTradeStatisticsRequest { const GetTradeStatisticsRequest(); }
class GetTradeStatisticsReply { final List<TradeStatistics3> statistics; const GetTradeStatisticsReply({this.statistics = const []}); }
