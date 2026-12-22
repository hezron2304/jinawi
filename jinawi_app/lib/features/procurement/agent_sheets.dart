import 'package:flutter/material.dart';
import '../../core/agent/jinawi_agent.dart';
import '../../core/data/mock_data.dart';
import '../../core/format.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_theme.dart';

/// Penjelasan singkat: apa itu asisten, bagaimana cara memakainya,
/// dan batas aman yang tidak pernah dilanggar.
Future<void> showAgentHelpSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return _SheetShell(
        icon: Icons.auto_awesome_rounded,
        title: 'Cara kerja Asisten',
        subtitle: 'Empat langkah. Kamu tetap yang memutuskan.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _HelpStep(
              number: '1',
              icon: Icons.edit_note_rounded,
              title: 'Tulis pesanan',
              body: 'Contoh: "150 nasi kotak besok jam 06.00". Asisten membaca jumlah porsi dan jam antar.',
            ),
            _HelpStep(
              number: '2',
              icon: Icons.storefront_rounded,
              title: 'Asisten cari harga',
              body: 'Asisten menghubungi toko tiruan, membandingkan harga + ongkir + jam antar, lalu menghitung modal per porsi.',
            ),
            _HelpStep(
              number: '3',
              icon: Icons.tune_rounded,
              title: 'Pilih opsi penyelamatan',
              body: 'Kalau modal melewati batasmu, pilih salah satu opsi. Angka dampaknya langsung dihitung ulang.',
            ),
            _HelpStep(
              number: '4',
              icon: Icons.verified_user_rounded,
              title: 'Setujui atau tolak',
              body: 'Tidak ada pesanan yang dikirim sebelum kamu menekan Setujui. Kamu juga bisa menolak kapan saja.',
            ),
            SizedBox(height: 16),
            _SafetyPromise(),
          ],
        ),
      );
    },
  );
}

/// Panel khusus presentasi: mengubah skenario kasus dan kanal toko.
/// Disembunyikan dari alur utama supaya pengguna tidak bingung.
Future<void> showDemoLabSheet(BuildContext context) {
  final agent = JinawiScope.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return AnimatedBuilder(
        animation: agent,
        builder: (ctx, _) {
          return _SheetShell(
            icon: Icons.science_rounded,
            title: 'Mode Demo',
            subtitle: 'Untuk presentasi. Data di sini sintetis.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Skenario kasus',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                const SizedBox(height: 8),
                ...AgentScenario.values.map((scenario) {
                  final selected = agent.scenario == scenario;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () {
                        agent.setScenario(scenario);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Skenario ${scenario.title} dimuat.')),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primarySoft : AppColors.surfaceSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? AppColors.primary : AppColors.border,
                            width: selected ? 1.4 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selected
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: selected ? AppColors.primaryDark : AppColors.textMuted,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    scenario.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    scenario.description,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                const Text(
                  'Kanal toko',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ChannelMode.values.map((mode) {
                    final selected = agent.channelMode == mode;
                    return ChoiceChip(
                      label: Text(mode.label),
                      selected: selected,
                      onSelected: (_) => agent.setChannelMode(mode),
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Mode tautan WA menampilkan tautan wa.me yang harus dikirim manusia. '
                  'Asisten tidak pernah mengirim pesan tanpa persetujuan.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.4),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      agent.resetFlow();
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text('Mulai alur dari nol'),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// Katalog harga bahan. Dipakai dari Beranda dan dari langkah penawaran.
Future<void> showIngredientCatalogSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _IngredientCatalogSheet(),
  );
}

/// Lembar konfirmasi sebelum aksi L2 dijalankan.
/// Mengembalikan 'approve', 'reject', atau null jika ditutup.
Future<String?> showApprovalSheet(
  BuildContext context,
  JinawiAgentController agent,
) {
  final basket = agent.basket;
  final margin = agent.marginReport;
  final order = agent.parsedOrder;
  if (basket == null || order == null) return Future.value(null);

  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return _SheetShell(
        icon: Icons.verified_user_rounded,
        title: 'Konfirmasi pesanan',
        subtitle: 'Periksa sekali lagi sebelum asisten mengirim.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _KeyValue(label: 'Pesanan', value: '${order.portions} porsi'),
                  const SizedBox(height: 6),
                  _KeyValue(label: 'Menu', value: order.menuName),
                  const SizedBox(height: 6),
                  _KeyValue(label: 'Antar sebelum', value: 'jam ${order.deadlineFormatted}'),
                  const SizedBox(height: 6),
                  _KeyValue(label: 'Total belanja', value: rupiah(basket.totalSpend), bold: true),
                  const SizedBox(height: 6),
                  _KeyValue(
                    label: 'Plafon harian',
                    value: rupiah(agent.config.dailySpendCap),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Rincian belanja',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
            ),
            const SizedBox(height: 8),
            ...basket.lines.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${line.ingredientName} • ${line.qtyKg.toStringAsFixed(1)} kg • ${line.shopName}',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                    Text(
                      rupiah(line.lineTotal),
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ),
            if (margin != null && margin.isOverTarget) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warningSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Modal masih ${(margin.costRatio * 100).toStringAsFixed(1)}% '
                        '(batas ${(margin.targetRatio * 100).toStringAsFixed(0)}%). '
                        'Kamu tetap bisa lanjut, tetapi margin akan tertekan.',
                        style: const TextStyle(fontSize: 12, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: basket.withinDailyCap ? () => Navigator.pop(ctx, 'approve') : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.send_rounded, size: 18),
                label: Text(
                  basket.withinDailyCap
                      ? 'Setujui & Kirim Pesanan'
                      : 'Tidak bisa dikirim: melebihi plafon',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Ubah'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx, 'reject'),
                    style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                    child: const Text('Tolak'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Center(
              child: Text(
                'Asisten tidak memindahkan uang. Ini hanya pesanan ke toko.',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Sheet shell & small building blocks
// ---------------------------------------------------------------------------

class _SheetShell extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  const _SheetShell({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: AppColors.primaryDark, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpStep extends StatelessWidget {
  final String number;
  final IconData icon;
  final String title;
  final String body;

  const _HelpStep({
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, color: AppColors.primaryDark, size: 20),
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    width: 14,
                    height: 14,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryDark,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      number,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyPromise extends StatelessWidget {
  const _SafetyPromise();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.limeSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.shield_rounded, color: AppColors.primaryDark, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Janji aman',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
                SizedBox(height: 2),
                Text(
                  'Asisten tidak memindahkan uang dan tidak mengubah resep tanpa persetujuanmu. '
                  'Kalau harga rujukan kosong, asisten bilang tidak bisa menilai — bukan menebak.',
                  style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyValue extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _KeyValue({required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          ),
        ),
        Text(
          value,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _IngredientCatalogSheet extends StatefulWidget {
  const _IngredientCatalogSheet();

  @override
  State<_IngredientCatalogSheet> createState() => _IngredientCatalogSheetState();
}

class _IngredientCatalogSheetState extends State<_IngredientCatalogSheet> {
  String _query = '';
  String? _category;

  static const _categories = ['Sayur', 'Daging', 'Telur', 'Beras', 'Minyak'];

  @override
  Widget build(BuildContext context) {
    final items = MockRepository.catalogIngredients.where((item) {
      final matchCategory = _category == null || item.category == _category;
      final matchQuery = _query.isEmpty ||
          item.name.toLowerCase().contains(_query) ||
          item.category.toLowerCase().contains(_query);
      return matchCategory && matchQuery;
    }).toList();

    return _SheetShell(
      icon: Icons.menu_book_rounded,
      title: 'Katalog harga bahan',
      subtitle: 'Harga rujukan demo. Bukan harga pasti di lokasi kamu.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Cari bahan...',
                hintStyle: TextStyle(fontSize: 13, color: AppColors.textMuted),
                border: InputBorder.none,
                icon: Icon(Icons.search_rounded, color: AppColors.primary, size: 20),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _CategoryChip(
                  label: 'Semua',
                  selected: _category == null,
                  onTap: () => setState(() => _category = null),
                ),
                ..._categories.map(
                  (c) => _CategoryChip(
                    label: c,
                    selected: _category == c,
                    onTap: () => setState(() => _category = _category == c ? null : c),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Bahan tidak ditemukan.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            )
          else
            ...items.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                          ),
                          Text(
                            item.category,
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${rupiah(item.todayPrice)}/${item.unit}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                        Text(
                          '${item.changePercent >= 0 ? '+' : ''}${item.changePercent.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: item.changePercent > 0
                                ? AppColors.danger
                                : item.changePercent < 0
                                    ? AppColors.success
                                    : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? AppColors.primary : AppColors.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.text,
            ),
          ),
        ),
      ),
    );
  }
}
