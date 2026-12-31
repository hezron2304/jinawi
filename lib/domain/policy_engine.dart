import 'deterministic_engine.dart';
import 'models.dart';

class PolicyDecision {
  final bool allowed;
  final String reason;
  const PolicyDecision._(this.allowed, this.reason);

  factory PolicyDecision.allow([String reason = 'Lolos kebijakan']) =>
      PolicyDecision._(true, reason);

  factory PolicyDecision.deny(String reason) => PolicyDecision._(false, reason);
}

/// Deterministic Policy Engine enforcing safety boundaries in code,
/// independent of LLM prompts (merged from jinawi-v1.0 + zoe-V1.0).
class PolicyEngine {
  final Set<String> _confirmedKeys = {};
  final Set<String> _registeredShopPhones = {};

  PolicyEngine({Iterable<String> registeredPhones = const []}) {
    updateRegisteredPhones(registeredPhones);
  }

  void updateRegisteredPhones(Iterable<String> registeredPhones) {
    _registeredShopPhones
      ..clear()
      ..addAll(
        registeredPhones
            .map((phone) => phone.trim())
            .where((phone) => phone.isNotEmpty),
      );
  }

  PolicyDecision checkDailySpendCap(int totalSpend, BusinessProfile profile) {
    if (totalSpend > profile.dailySpendCap) {
      return PolicyDecision.deny(
        'Total belanja ${DeterministicEngine.formatRupiahPlain(totalSpend)} melebihi plafon harian ${DeterministicEngine.formatRupiahPlain(profile.dailySpendCap)}.',
      );
    }
    return PolicyDecision.allow();
  }

  PolicyDecision checkCounterOffer({
    required int round,
    required int proposedPricePerKg,
    required PriceBand? band,
    required BusinessProfile profile,
  }) {
    if (round > profile.maxCounterRounds) {
      return PolicyDecision.deny(
        'Batas putaran tawar (${profile.maxCounterRounds}) tercapai.',
      );
    }
    if (band != null && band.isAvailable && proposedPricePerKg < band.minPrice) {
      return PolicyDecision.deny(
        'Tawaran ${DeterministicEngine.formatRupiahPlain(proposedPricePerKg)}/kg di bawah batas bawah pita rujukan ${DeterministicEngine.formatRupiahPlain(band.minPrice)}/kg.',
      );
    }
    return PolicyDecision.allow();
  }

  PolicyDecision checkL2Approval({
    required ProcurementRun run,
    required String? approvedCartHash,
    required BusinessProfile profile,
  }) {
    final capCheck = checkDailySpendCap(run.totalSpend, profile);
    if (!capCheck.allowed) return capCheck;

    if (approvedCartHash == null || approvedCartHash.isEmpty) {
      return PolicyDecision.deny(
        'Aksi L2 ditolak: belum ada persetujuan pemilik (Setujui G2).',
      );
    }
    if (approvedCartHash != run.cartHash) {
      return PolicyDecision.deny(
        'Persetujuan tidak berlaku: isi keranjang berubah (${approvedCartHash.substring(0, 8)} != ${run.cartHash.substring(0, 8)}).',
      );
    }
    return PolicyDecision.allow(
      'Persetujuan valid untuk #${run.cartHash.substring(0, 8)}.',
    );
  }

  /// Idempotency guard for confirm_order: returns false if already confirmed.
  bool tryAcquireConfirmOrder(String key) => _confirmedKeys.add(key);

  bool isAlreadyConfirmed(String key) => _confirmedKeys.contains(key);

  void releaseConfirmOrder(String key) => _confirmedKeys.remove(key);

  void resetIdempotency() => _confirmedKeys.clear();

  /// Detects hidden prompt-injection instructions inside shop replies.
  static String? detectPromptInjection(String rawMessage) {
    final (detected, note) = DeterministicEngine.detectPromptInjection(rawMessage);
    return detected ? note : null;
  }

  /// Verifies incoming WhatsApp/Telegram webhook sender against registered shops.
  bool isRegisteredShopPhone(String phone) => _registeredShopPhones.isEmpty ||
      _registeredShopPhones.contains(phone.trim());
}

