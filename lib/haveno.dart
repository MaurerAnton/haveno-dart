/// Dart client for Haveno — a Monero-based decentralized exchange.
///
/// This library provides a Dart interface to the Haveno daemon gRPC API.
/// Port of [haveno-ts](https://github.com/haveno-dex/haveno-ts).
///
/// ## Usage
///
/// ```dart
/// import 'package:haveno_dart/haveno.dart';
///
/// void main() async {
///   final client = HavenoClient('http://localhost:8079', 'password');
///   final version = await client.getVersion();
///   print('Haveno version: $version');
///
///   final balances = await client.getBalances();
///   print('Balance: ${balances.balance} XMR');
///
///   await client.disconnect();
/// }
/// ```
library haveno_dart;

export 'src/haveno_client.dart';
export 'src/haveno_error.dart';
export 'src/haveno_utils.dart';
export 'src/task_looper.dart';
export 'src/protobuf/protobuf.dart' show
  // Account
  GetVersionRequest, GetVersionReply,
  AccountExistsRequest, AccountExistsReply,
  IsAccountOpenRequest, IsAccountOpenReply,
  CreateAccountRequest,
  OpenAccountRequest,
  IsAppInitializedRequest, IsAppInitializedReply,
  ChangePasswordRequest,
  // XMR / Wallet
  XmrBalanceInfo, XmrTx, XmrDestination,
  XmrIncomingTransfer, XmrOutgoingTransfer,
  BalancesInfo,
  GetBalancesRequest, GetBalancesReply,
  GetXmrSeedRequest, GetXmrSeedReply,
  GetXmrPrimaryAddressRequest, GetXmrPrimaryAddressReply,
  GetXmrNewSubaddressRequest, GetXmrNewSubaddressReply,
  GetXmrTxsRequest, GetXmrTxsReply,
  CreateXmrTxRequest, CreateXmrTxReply,
  CreateXmrSweepTxsRequest, CreateXmrSweepTxsReply,
  RelayXmrTxsRequest, RelayXmrTxsReply,
  GetHeightRequest, GetHeightReply,
  // Market / Price
  MarketPriceRequest, MarketPriceReply,
  MarketPricesRequest, MarketPricesReply,
  MarketPriceInfo,
  MarketDepthRequest, MarketDepthReply,
  MarketDepthInfo,
  // Offers
  OfferInfo,
  GetOffersRequest, GetOffersReply,
  GetMyOffersRequest, GetMyOffersReply,
  GetMyOfferRequest, GetMyOfferReply,
  PostOfferRequest, PostOfferReply,
  EditOfferRequest, EditOfferReply,
  DeactivateOfferRequest,
  ActivateOfferRequest,
  CancelOfferRequest,
  TakeOfferRequest, TakeOfferReply,
  // Trades
  TradeInfo, ContractInfo,
  GetTradeRequest, GetTradeReply,
  GetTradesRequest, GetTradesReply,
  ConfirmPaymentSentRequest,
  ConfirmPaymentReceivedRequest,
  CompleteTradeRequest,
  GetChatMessagesRequest, GetChatMessagesReply,
  SendChatMessageRequest,
  // Payment accounts
  PaymentAccount, PaymentMethod,
  PaymentAccountForm, PaymentAccountFormField,
  CreatePaymentAccountRequest, CreatePaymentAccountReply,
  GetPaymentAccountsRequest, GetPaymentAccountsReply,
  GetPaymentMethodsRequest, GetPaymentMethodsReply,
  GetPaymentAccountFormRequest, GetPaymentAccountFormReply,
  CreateCryptoPaymentAccountRequest,
  ValidateFormFieldRequest,
  // Disputes
  Dispute, DisputeResult,
  GetDisputesRequest, GetDisputesReply,
  GetDisputeRequest, GetDisputeReply,
  OpenDisputeRequest,
  ResolveDisputeRequest,
  SendDisputeChatMessageRequest,
  // XMR Connections
  UrlConnection,
  AddConnectionRequest,
  RemoveConnectionRequest,
  GetConnectionRequest, GetConnectionReply,
  GetConnectionsRequest, GetConnectionsReply,
  SetConnectionRequest,
  CheckConnectionRequest, CheckConnectionReply,
  GetBestConnectionRequest, GetBestConnectionReply,
  SetAutoSwitchRequest,
  GetAutoSwitchRequest, GetAutoSwitchReply,
  // XMR Node
  XmrNodeSettings,
  IsXmrNodeOnlineRequest, IsXmrNodeOnlineReply,
  GetXmrNodeSettingsRequest, GetXmrNodeSettingsReply,
  StartXmrNodeRequest,
  StopXmrNodeRequest,
  // Notifications
  NotificationMessage, NotificationType,
  RegisterNotificationListenerRequest,
  SendNotificationRequest,
  // Dispute agents
  RegisterDisputeAgentRequest,
  UnregisterDisputeAgentRequest,
  // Trade statistics
  TradeStatistics3,
  GetTradeStatisticsRequest, GetTradeStatisticsReply,
  // Enums
  OfferDirection, AvailabilityResult,
  // Config
  PostOfferConfig, EditOfferConfig;
