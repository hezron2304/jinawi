import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/agent/jinawi_agent.dart';
import '../../core/data/mock_data.dart';
import '../../core/format.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/jinawi_widgets.dart';

class ProcurementScreen extends StatefulWidget {
  const ProcurementScreen({super.key});

  @override
  State<ProcurementScreen> createState() => _ProcurementScreenState();
}

class _ProcurementScreenState extends State<ProcurementScreen> {
  String _searchQuery = '';
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final agent = JinawiScope.of(context);
    final basket = agent.basket;
    final margin = agent.marginReport;
    final order = agent.parsedOrder;

    return SoftWaveBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          JinawiTopBar(
            onTraceTap: () => showAgentTraceSheet(context),
            onNotificationTap: () => showAgentTraceSheet(context),
            hasUnread: agent.trace.any((t) => t.isWarning),
          ),
          const SizedBox(height: 16),

          // Top Alert Banner matching Desain: Cabai Merah / Rawit +18%
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFDCF2C7), Color(0xFFEAF7DC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFCDE5B4)),
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.local_fire_department_rounded,
                    color: AppColors.danger,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: AppColors.danger,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_upward_rounded,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Cabai Rawit',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: AppColors.text,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(fontSize: 13.5, color: AppColors.text),
                          children: [
                            TextSpan(text: 'Harga naik '),
                            TextSpan(
                              text: '18%',
                              style: TextStyle(
                                color: AppColors.danger,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(text: ' hari ini'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Search Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.search_rounded, color: AppColors.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
                    decoration: const InputDecoration(
                      hintText: 'Cari bahan...',
                      hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => setState(() => _selectedCategory = null),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.tune_rounded, size: 18, color: AppColors.primaryDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Kategori Grid (2x3)
          Row(
            children: [
              const Text(
                'Kategori',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              if (_selectedCategory != null)
                InkWell(
                  onTap: () => setState(() => _selectedCategory = null),
                  child: const Text(
                    'Reset Filter',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                )
              else
                const Text(
                  'Lihat Semua >',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.05,
            children: [
              _CategoryCard(
                label: 'Sayur',
                icon: Icons.eco_rounded,
                color: const Color(0xFF4CAF50),
                selected: _selectedCategory == 'Sayur',
                onTap: () => setState(() => _selectedCategory = _selectedCategory == 'Sayur' ? null : 'Sayur'),
              ),
              _CategoryCard(
                label: 'Daging',
                icon: Icons.set_meal_rounded,
                color: const Color(0xFFE0665A),
                selected: _selectedCategory == 'Daging',
                onTap: () => setState(() => _selectedCategory = _selectedCategory == 'Daging' ? null : 'Daging'),
              ),
              _CategoryCard(
                label: 'Telur',
                icon: Icons.egg_rounded,
                color: const Color(0xFFE8A849),
                selected: _selectedCategory == 'Telur',
                onTap: () => setState(() => _selectedCategory = _selectedCategory == 'Telur' ? null : 'Telur'),
              ),
              _CategoryCard(
                label: 'Beras',
                icon: Icons.rice_bowl_rounded,
                color: const Color(0xFFC89D54),
                selected: _selectedCategory == 'Beras',
                onTap: () => setState(() => _selectedCategory = _selectedCategory == 'Beras' ? null : 'Beras'),
              ),
              _CategoryCard(
                label: 'Minyak',
                icon: Icons.water_drop_rounded,
                color: const Color(0xFFF2C94C),
                selected: _selectedCategory == 'Minyak',
                onTap: () => setState(() => _selectedCategory = _selectedCategory == 'Minyak' ? null : 'Minyak'),
              ),
              _CategoryCard(
                label: 'Lainnya',
                icon: Icons.more_horiz_rounded,
                color: AppColors.primary,
                selected: _selectedCategory == 'Lainnya',
                onTap: () => setState(() => _selectedCategory = null),
              ),
            ],
          ),

          // Filtered catalog preview when user searches or taps a category
          if (_searchQuery.isNotEmpty || _selectedCategory != null) ...[
            const SizedBox(height: 14),
            ...MockRepository.catalogIngredients
                .where((item) {
                  final matchCat = _selectedCategory == null || item.category == _selectedCategory;
                  final matchQ = _searchQuery.isEmpty ||
                      item.name.toLowerCase().contains(_searchQuery);
                  return matchCat && matchQ;
                })
                .map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                              Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text(item.category, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                            ],
                          ),
                        ),
                        Text(
                          '${rupiah(item.todayPrice)}/${item.unit}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
          ],

          const SizedBox(height: 14),

          // Bandingkan Harga Sekarang Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE5F4D4), Color(0xFFF0F9E6)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFD2E8BA)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.balance_rounded, color: AppColors.primaryDark, size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Bandingkan\nHarga Sekarang',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppColors.text,
                      height: 1.2,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => agent.runProcurementPipeline(
                    order?.rawText ?? 'Besok 150 nasi kotak, menu ayam goreng, antar sebelum jam 06.00',
                  ),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // === PANEL SKENARIO (A-E) & KANAL WHATSAPP ===
          _SectionTitle(
            title: 'Panel Skenario & Kanal Toko',
            trailing: GestureDetector(
              onTap: () => showAgentTraceSheet(context),
              child: const Text(
                'Buka Trace →',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: AgentScenario.values.map((sc) {
                final selected = agent.scenario == sc;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(sc.title),
                    selected: selected,
                    onSelected: (_) => agent.setScenario(sc),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.text,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            agent.scenario.description,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 10),
          Row(
            children: ChannelMode.values.map((m) {
              final selected = agent.channelMode == m;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(m.label, style: const TextStyle(fontSize: 12)),
                  selected: selected,
                  onSelected: (_) => agent.setChannelMode(m),
                  selectedColor: AppColors.primarySoft,
                ),
              );
            }).toList(),
          ),

          if (agent.channelMode == ChannelMode.link) ...[
            const SizedBox(height: 8),
            _WhatsAppLinkCard(agent: agent),
          ],

          const SizedBox(height: 18),

          // === PERBANDINGAN PENAWARAN TOKO ===
          if (order != null) ...[
            _SectionTitle(
              title: 'Penawaran Toko (${order.portions} porsi)',
              trailing: Text(
                'Antar ≤ ${order.deadlineFormatted}',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ),
            const SizedBox(height: 10),
            ...agent.quoteGroups.map((group) => _QuoteGroupCard(group: group)),
          ],

          const SizedBox(height: 16),

          // === PENJAGA MARGIN & REKAP DAMPAK ===
          if (margin != null) ...[
            _SectionTitle(
              title: 'Penjaga Margin & Rekap Dampak',
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: margin.isOverTarget ? AppColors.dangerSoft : AppColors.successSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${(margin.costRatio * 100).toStringAsFixed(1)}% / ${(margin.targetRatio * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: margin.isOverTarget ? AppColors.danger : AppColors.success,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _MarginGuardCard(agent: agent, margin: margin),
          ],

          const SizedBox(height: 18),

          // === ANTREAN PERSETUJUAN (L2 GATE) ===
          if (basket != null) ...[
            _SectionTitle(
              title: 'Antrean Persetujuan (Gerbang L2)',
              trailing: Text(
                basket.hash,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
            const SizedBox(height: 10),
            _ApprovalQueueCard(agent: agent, basket: basket),
          ],
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const _SectionTitle({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _WhatsAppLinkCard extends StatelessWidget {
  final JinawiAgentController agent;
  const _WhatsAppLinkCard({required this.agent});

  @override
  Widget build(BuildContext context) {
    final pakJoko = MockRepository.shops.first;
    final msg = 'Halo ${pakJoko.name}, mau tanya harga ayam 12 kg, beras 15 kg, cabai rawit 3 kg untuk besok sebelum jam 06.00.';
    final url = agent.buildWhatsAppLink(pakJoko, msg);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mode Tautan WA (Manusia yang mengirim)',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
          ),
          const SizedBox(height: 4),
          Text(
            url,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: url));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tautan wa.me disalin ke clipboard')),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: const Text('Salin Tautan wa.me', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuoteGroupCard extends StatelessWidget {
  final IngredientQuoteGroup group;
  const _QuoteGroupCard({required this.group});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${group.need.name} (${group.need.requiredKg.toStringAsFixed(1)} kg)',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: group.referenceBand.isAvailable
                      ? AppColors.surfaceSoft
                      : AppColors.warningSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  group.referenceBand.formattedRange,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: group.referenceBand.isAvailable
                        ? AppColors.primaryDark
                        : AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...group.quotes.map((q) {
            final isBest = q.status == QuoteStatus.best;
            final isBad = q.status == QuoteStatus.late ||
                q.status == QuoteStatus.outOfStock ||
                q.status == QuoteStatus.expensive;
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isBest
                    ? AppColors.successSoft
                    : isBad
                        ? AppColors.dangerSoft.withValues(alpha: 0.55)
                        : AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isBest ? AppColors.success.withValues(alpha: 0.45) : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          q.shopName,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        Text(
                          q.status == QuoteStatus.outOfStock
                              ? 'Stok tidak tersedia'
                              : '${rupiah(q.pricePerKg)}/kg • Ongkir ${rupiah(q.shipping)} • Antar ${q.etaFormatted}',
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (q.landedTotalForNeed > 0)
                        Text(
                          rupiah(q.landedTotalForNeed),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      Text(
                        q.badge,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isBest
                              ? AppColors.success
                              : isBad
                                  ? AppColors.danger
                                  : AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MarginGuardCard extends StatelessWidget {
  final JinawiAgentController agent;
  final MarginReport margin;
  const _MarginGuardCard({required this.agent, required this.margin});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: margin.isOverTarget ? AppColors.warning : AppColors.success,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Modal ${rupiah(margin.costPerPortion)} / porsi',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    Text(
                      'Harga jual ${rupiah(margin.sellingPrice)} • ${margin.isOverTarget ? "Melebihi batas ${rupiah(margin.overBudgetPerPortion)}/porsi (${rupiah(margin.overBudgetPerDay)}/hari)" : "Aman sesuai target ≤ ${(margin.targetRatio * 100).toStringAsFixed(0)}%"}',
                      style: TextStyle(
                        fontSize: 12,
                        color: margin.isOverTarget ? AppColors.danger : AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...margin.breakdown.map(
            (b) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Text(b.label, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                  const Spacer(),
                  Text(rupiah(b.perPortion), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const Divider(height: 18),
          const Text(
            'Opsi Penyelamatan Margin (Rekap Dampak):',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(height: 8),
          ...agent.rescueOptions.map((opt) {
            final selected = agent.selectedRescueId == opt.id;
            return InkWell(
              onTap: () => agent.selectRescueOption(selected ? null : opt.id),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primarySoft
                      : opt.isRecommendedCombo
                          ? AppColors.limeSoft.withValues(alpha: 0.6)
                          : AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                      color: selected ? AppColors.primaryDark : AppColors.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opt.title,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                          ),
                          Text(
                            opt.description,
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${(opt.newRatio * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: opt.newRatio <= margin.targetRatio
                                ? AppColors.success
                                : AppColors.primaryDark,
                          ),
                        ),
                        Text(
                          'Hemat ${rupiahShort(opt.dailySaving)}',
                          style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ApprovalQueueCard extends StatelessWidget {
  final JinawiAgentController agent;
  final Basket basket;
  const _ApprovalQueueCard({required this.agent, required this.basket});

  @override
  Widget build(BuildContext context) {
    final stage = agent.stage;
    final mismatch = agent.mismatch;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: stage == OrderStage.mismatchHeld
              ? AppColors.danger
              : stage == OrderStage.confirmed
                  ? AppColors.success
                  : AppColors.primary,
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...basket.lines.map(
            (l) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l.ingredientName} (${l.qtyKg.toStringAsFixed(1)} kg) • ${l.shopName}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(rupiah(l.lineTotal), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                ],
              ),
            ),
          ),
          const Divider(height: 18),
          Row(
            children: [
              const Text('Total Belanja', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const Spacer(),
              Text(
                rupiah(basket.totalSpend),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Plafon harian: ${rupiah(agent.config.dailySpendCap)} • Status: ${basket.withinDailyCap ? "Aman" : "Melebihi plafon"}',
            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),

          if (stage == OrderStage.mismatchHeld && mismatch != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.danger),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pesanan Ditahan: Konfirmasi Toko Berbeda',
                    style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.danger),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${mismatch.shopName} mengonfirmasi ${mismatch.ingredientName} ${rupiah(mismatch.confirmedPricePerKg)}/kg (penawaran awal ${rupiah(mismatch.quotedPricePerKg)}/kg). Selisih ${rupiah(mismatch.totalDifference)}.',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () => agent.resolveMismatch(acceptDifference: true),
                          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                          child: const Text('Terima Selisih'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => agent.resolveMismatch(acceptDifference: false),
                          style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
                          child: const Text('Batalkan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else if (stage == OrderStage.confirmed) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.successSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: AppColors.success),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pesanan terkonfirmasi & cocok dengan keranjang yang disetujui!',
                      style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryDark),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (stage == OrderStage.rejected) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Pesanan dibatalkan oleh pemilik.',
                style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.danger),
              ),
            ),
          ] else ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  final decision = agent.approveAndConfirmOrder();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(decision.reason)),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.verified_rounded),
                label: const Text(
                  'Setujui & Kirim Pesanan',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
