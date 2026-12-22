import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jinawi_app/main.dart';
import 'package:jinawi_app/core/agent/jinawi_agent.dart';
import 'package:jinawi_app/core/models/models.dart';

/// Memuat font Roboto asli agar pengukuran lebar teks di test mendekati perangkat.
Future<void> _loadRealFonts() async {
  Directory? dir = File(Platform.resolvedExecutable).parent;
  Directory? fontDir;
  for (var i = 0; i < 8 && dir != null; i++) {
    final candidate = Directory(
      '${dir.path}${Platform.pathSeparator}bin${Platform.pathSeparator}cache'
      '${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts',
    );
    if (candidate.existsSync()) {
      fontDir = candidate;
      break;
    }
    if (dir.parent.path == dir.path) break;
    dir = dir.parent;
  }
  if (fontDir == null) return;

  Future<ByteData> bytes(String name) async {
    final data = await File('${fontDir!.path}${Platform.pathSeparator}$name').readAsBytes();
    return ByteData.sublistView(data);
  }

  final roboto = FontLoader('Roboto')..addFont(bytes('roboto-regular.ttf'));
  await roboto.load();
  final icons = FontLoader('MaterialIcons')..addFont(bytes('materialicons-regular.otf'));
  await icons.load();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadRealFonts();
  });
  Future<void> pumpApp(WidgetTester tester, {Size size = const Size(360, 800)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const JinawiApp());
    await tester.pumpAndSettle();
  }

  testWidgets('Alur Asisten: ringkasan, opsi, dan konfirmasi di layar sempit', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Asisten'));
    await tester.pumpAndSettle();

    // Hero & langkah awal terlihat
    expect(find.text('Asisten Pengadaan'), findsOneWidget);
    expect(find.text('Pesanan yang dipahami'), findsOneWidget);

    // Gulir sampai kartu modal & opsi
    await tester.scrollUntilVisible(find.text('Campur cabai + kurangi ayam'), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Campur cabai + kurangi ayam'));
    await tester.pumpAndSettle();

    // Setelah memilih opsi, keranjang berubah dan masih dalam batas
    expect(find.textContaining('Opsi dipakai'), findsOneWidget);

    // Tombol setujui di bagian bawah membuka lembar konfirmasi
    await tester.tap(find.text('Setujui'));
    await tester.pumpAndSettle();
    expect(find.text('Konfirmasi pesanan'), findsOneWidget);

    final confirmButton = find.text('Setujui & Kirim Pesanan').last;
    await tester.ensureVisible(confirmButton);
    await tester.pumpAndSettle();
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();

    expect(find.text('Pesanan terkirim'), findsOneWidget);
  });

  testWidgets('Alur kosong: mulai dari nol lalu tulis pesanan sendiri', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Asisten'));
    await tester.pumpAndSettle();

    final controller = tester
        .widget<JinawiScope>(find.byType(JinawiScope))
        .notifier!;
    controller.resetFlow();
    await tester.pumpAndSettle();

    expect(find.text('Apa yang mau dipesan?'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '80 nasi kotak jam 07.00');
    await tester.pumpAndSettle();
    final searchButton = find.text('Cari harga & hitung modal');
    await tester.ensureVisible(searchButton);
    await tester.pumpAndSettle();
    await tester.tap(searchButton);
    await tester.pumpAndSettle();

    expect(find.text('Pesanan yang dipahami'), findsOneWidget);
    expect(find.textContaining('80'), findsWidgets);
    expect(controller.exampleLoaded, isFalse);
  });

  testWidgets('Skenario C: selisih konfirmasi ditahan lalu diterima pemilik', (tester) async {
    await pumpApp(tester);
    final controller = tester.widget<JinawiScope>(find.byType(JinawiScope)).notifier!;
    controller.setScenario(AgentScenario.confirmationMismatch);

    await tester.tap(find.text('Asisten'));
    await tester.pumpAndSettle();

    // Pilih opsi agar margin aman, lalu pesanan siap disetujui
    controller.selectRescueOption('combo_1_2');
    await tester.pumpAndSettle();
    expect(find.text('Giliranmu: periksa lalu setujui'), findsOneWidget);

    final bottomApprove = find.text('Setujui').last;
    await tester.tap(bottomApprove);
    await tester.pumpAndSettle();

    final confirmButton = find.text('Setujui & Kirim Pesanan').last;
    await tester.ensureVisible(confirmButton);
    await tester.pumpAndSettle();
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();

    // Toko mengonfirmasi harga berbeda → ditahan
    expect(controller.stage, OrderStage.mismatchHeld);
    expect(find.text('Giliranmu: putuskan selisih harga'), findsOneWidget);

    final accept = find.text('Terima selisih');
    await tester.scrollUntilVisible(accept, 300);
    await tester.pumpAndSettle();
    expect(find.text('Pesanan ditahan'), findsOneWidget);
    await tester.ensureVisible(accept);
    await tester.pumpAndSettle();
    await tester.tap(accept);
    await tester.pumpAndSettle();

    expect(controller.stage, OrderStage.confirmed);
    expect(controller.acceptedDifference, isNotNull);
    expect(find.text('Pesanan terkirim'), findsWidgets);
    expect(find.textContaining('menerima selisih harga'), findsOneWidget);
  });

  testWidgets('Mode tautan WA dan rincian penawaran tampil tanpa overflow', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Asisten'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.science_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tautan WA (wa.me)'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Mode tautan WA: kamu yang mengirim'), 250);
    await tester.pumpAndSettle();
    expect(find.text('Salin tautan wa.me'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final seeAll = find.text('Lihat semua penawaran');
    await tester.ensureVisible(seeAll);
    await tester.pumpAndSettle();
    await tester.tap(seeAll);
    await tester.pumpAndSettle();
    expect(find.textContaining('Harga rujukan'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mode demo & bantuan bisa dibuka tanpa overflow', (tester) async {
    await pumpApp(tester, size: const Size(360, 740));

    await tester.tap(find.text('Asisten'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.science_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Mode Demo'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cara pakai'));
    await tester.pumpAndSettle();
    expect(find.text('Cara kerja Asisten'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
