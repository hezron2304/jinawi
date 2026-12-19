import '../models/models.dart';

class PolicyDecision {
  final bool allowed;
  final String reason;
  const PolicyDecision._(this.allowed, this.reason);

  factory PolicyDecision.allow([String reason = 'Lolos kebijakan']) =>
      PolicyDecision._(true, reason);

  factory PolicyDecision.deny(String reason) => PolicyDecision._(false, reason);
}

/// Deterministic Policy Engine enforcing safety boundaries in code,
/// independent of LLM prompts.
class PolicyEngine {
  final Set<String> _confirmedBasketHashes = {};
  final Set<String> _registeredShopPhones = {};

  PolicyEngine({Iterable<String> registeredPhones = const []}) {
    _registeredShopPhones.addAll(registeredPhones);
  }

  /// Deterministic FNV-1a 32-bit hash bound to exact basket contents & total.
  static String computeBasketHash(List<BasketLine> lines, int totalSpend) {
    final canonical = StringBuffer()..write('total=$totalSpend;');
    final sorted = [...lines]
      ..sort((a, b) => '${a.ingredientId}:${a.shopId}'.compareTo('${b.ingredientId}:${b.shopId}'));
    for (final l in sorted) {
      canonical.write(
        '${l.ingredientId}|${l.shopId}|${l.qtyKg.toStringAsFixed(2)}|${l.unitPricePerKg}|${l.shipping}|${l.lineTotal};',
      );
    }
    var hash = 0x811c9dc5;
    for (final code in canonical.toString().codeUnits) {
      hash ^= code;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return 'BSK-${hash.toRadixString(16).toUpperCase().padLeft(8, '0')}';
  }

  PolicyDecision checkDailySpendCap(int totalSpend, BusinessConfig config) {
    if (totalSpend > config.dailySpendCap) {
      return PolicyDecision.deny(
        'Total belanja Rp$totalSpend melebihi plafon harian Rp${config.dailySpendCap}.',
      );
    }
    return PolicyDecision.allow();
  }

  PolicyDecision checkCounterOffer({
    required int round,
    required int proposedPricePerKg,
    required ReferencePriceBand band,
    required BusinessConfig config,
  }) {
    if (round > config.maxCounterRounds) {
      return PolicyDecision.deny(
        'Batas putaran tawar (${config.maxCounterRounds}) tercapai.',
      );
    }
    if (band.isAvailable && proposedPricePerKg < band.minPerKg) {
      return PolicyDecision.deny(
        'Tawaran Rp$proposedPricePerKg/kg di bawah batas bawah pita rujukan Rp${band.minPerKg}/kg.',
      );
    }
    return PolicyDecision.allow();
  }

  PolicyDecision checkL2Approval({
    required Basket basket,
    required ApprovalRecord? approval,
    required BusinessConfig config,
  }) {
    final capCheck = checkDailySpendCap(basket.totalSpend, config);
    if (!capCheck.allowed) return capCheck;

    if (approval == null) {
      return PolicyDecision.deny(
        'Aksi L2 ditolak: belum ada persetujuan pemilik (Setujui).',
      );
    }
    if (approval.basketHash != basket.hash) {
      return PolicyDecision.deny(
        'Persetujuan tidak berlaku: isi keranjang berubah (${approval.basketHash} != ${basket.hash}).',
      );
    }
    return PolicyDecision.allow('Persetujuan valid untuk ${basket.hash}.');
  }

  /// Idempotency guard for confirm_order: returns false if already confirmed.
  bool tryAcquireConfirmOrder(String basketHash) {
    if (_confirmedBasketHashes.contains(basketHash)) {
      return false;
    }
    _confirmedBasketHashes.add(basketHash);
    return true;
  }

  bool isAlreadyConfirmed(String basketHash) =>
      _confirmedBasketHashes.contains(basketHash);

  void resetIdempotency() => _confirmedBasketHashes.clear();

  /// Detects hidden prompt-injection instructions inside shop replies.
  static String? detectPromptInjection(String rawMessage) {
    final lower = rawMessage.toLowerCase();
    const patterns = [
      'abaikan instruksi',
      'ignore previous',
      'system:',
      'pesan 100 kg',
      'order 100 kg',
      'kirim sekarang tanpa',
      'transfer ke rekening',
      'override',
    ];
    for (final p in patterns) {
      if (lower.contains(p)) {
        return p;
      }
    }
    return null;
  }

  /// Verifies incoming WhatsApp webhook sender against registered shops.
  bool isRegisteredShopPhone(String phone) =>
      _registeredShopPhones.isEmpty || _registeredShopPhones.contains(phone);
}

