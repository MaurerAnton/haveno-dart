import 'dart:convert';
import 'dart:math';
import 'package:decimal/decimal.dart';
import 'package:logging/logging.dart';
import 'package:protobuf/protobuf.dart';

/// Static utility class for logging, XMR atomic unit math, and payment form operations.
class HavenoUtils {
  static final Logger _logger = Logger('HavenoUtils');
  static int _logLevel = 0;

  /// Atomic units (piconero) per 1 XMR.
  static const BigInt auPerXmr = BigInt.from(1000000000000);

  /// Set the log verbosity level (0 = off, 1+ = on).
  static void setLogLevel(int level) {
    _logLevel = level;
  }

  /// Get the current log level.
  static int getLogLevel() => _logLevel;

  /// Log a message at the given level.
  static void log(int level, String msg) {
    if (level <= _logLevel) {
      _logger.info(msg);
    }
  }

  /// Wait for a given duration.
  static Future<void> waitFor(Duration duration) async {
    await Future.delayed(duration);
  }

  /// Convert XMR amount (decimal) to atomic units (piconero).
  static BigInt xmrToAtomicUnits(double amountXmr) {
    return xmrDecimalToAtomicUnits(Decimal.parse(amountXmr.toString()));
  }

  /// Convert XMR amount (String) to atomic units (piconero).
  static BigInt xmrStringToAtomicUnits(String amountXmr) {
    return xmrDecimalToAtomicUnits(Decimal.parse(amountXmr));
  }

  /// Convert XMR Decimal to atomic units (piconero).
  static BigInt xmrDecimalToAtomicUnits(Decimal amountXmr) {
    final result = amountXmr * Decimal.fromBigInt(auPerXmr);
    return BigInt.parse(result.toStringAsFixed(0));
  }

  /// Convert atomic units (piconero) to XMR (double).
  static double atomicUnitsToXmr(BigInt amountAu) {
    final d = Decimal.fromBigInt(amountAu) / Decimal.fromBigInt(auPerXmr);
    return d.toDouble();
  }

  /// Divide two atomic unit amounts, returning a ratio.
  static double divide(BigInt au1, BigInt au2) {
    if (au2 == BigInt.zero) return 0;
    final d1 = Decimal.fromBigInt(au1);
    final d2 = Decimal.fromBigInt(au2);
    return (d1 / d2).toDouble();
  }

  /// Multiply atomic units by a number or BigInt.
  static BigInt multiply(BigInt a, dynamic b) {
    final da = Decimal.fromBigInt(a);
    Decimal db;
    if (b is BigInt) {
      db = Decimal.fromBigInt(b);
    } else if (b is num) {
      db = Decimal.parse(b.toString());
    } else {
      throw ArgumentError('b must be BigInt or num');
    }
    return BigInt.parse((da * db).toStringAsFixed(0));
  }

  /// Calculate percentage difference between two atomic unit values.
  static double percentageDiff(BigInt a, BigInt b) {
    if (a == BigInt.zero && b == BigInt.zero) return 0;
    if (a == BigInt.zero) return 100;
    final diff = (a - b).abs();
    return divide(diff, a) * 100;
  }

  /// Absolute value of BigInt.
  static BigInt abs(BigInt a) => a.abs();

  /// Maximum of two BigInts.
  static BigInt max(BigInt a, BigInt b) => a > b ? a : b;

  /// Minimum of two BigInts.
  static BigInt min(BigInt a, BigInt b) => a < b ? a : b;

  /// Format a Unix timestamp in milliseconds to a human-readable string.
  static String formatTimestamp(int timestampMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(timestampMs, isUtc: true);
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';
  }

  /// Get the current UTC timestamp in milliseconds.
  static int nowMs() => DateTime.now().toUtc().millisecondsSinceEpoch;

  /// Encode bytes to hex string.
  static String bytesToHex(List<int> bytes) => hex.encode(bytes);

  /// Decode hex string to bytes.
  static List<int> hexToBytes(String hexStr) => hex.decode(hexStr);
}
