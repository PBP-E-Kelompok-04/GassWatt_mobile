import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasswatt_mobile/widgets/admin_charts.dart';

void main() {
  group('AdminDonutChartCard Widget Tests', () {
    testWidgets('menampilkan pesan kosong jika total emisi 0', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AdminDonutChartCard(
              items: [
                CategoryChartItem(
                  label: 'Listrik',
                  value: 0,
                  color: Colors.green,
                ),
                CategoryChartItem(
                  label: 'Transportasi',
                  value: 0,
                  color: Colors.blue,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Kategori Emisi Terbesar'), findsOneWidget);
      expect(find.text('Belum ada data emisi per kategori.'), findsOneWidget);
    });

    testWidgets(
      'menormalisasi label kategori, menghitung persentase, dan merespons tap legend',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: AdminDonutChartCard(
                  items: [
                    CategoryChartItem(
                      label: 'Listrik',
                      value: 5.0,
                      color: Colors.grey,
                    ),
                    CategoryChartItem(
                      label: 'Transportasi',
                      value: 3.0,
                      color: Colors.grey,
                    ),
                    CategoryChartItem(
                      label: 'Barang Sekali Pakai',
                      value: 2.0,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(find.text('Kategori Emisi Terbesar'), findsOneWidget);
        expect(find.text('Perangkat Listrik'), findsOneWidget);
        expect(find.text('Transportasi'), findsOneWidget);
        expect(find.text('Barang Reusable'), findsOneWidget);

        expect(find.text('(50%)'), findsOneWidget);
        expect(find.text('(30%)'), findsOneWidget);
        expect(find.text('(20%)'), findsOneWidget);

        // Tap pada item legend harus memicu highlight tanpa error
        await tester.tap(find.text('Perangkat Listrik'));
        await tester.pumpAndSettle();

        expect(find.byType(CustomPaint), findsWidgets);
      },
    );
  });

  group('AdminTrendChartCard Widget Tests', () {
    testWidgets(
      'merender grafik tren dan bisa ganti filter harian ke bulanan',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: AdminTrendChartCard(
                  year: 2026,
                  dailyPoints: [
                    TrendChartPoint(label: 'Sen', value: 2),
                    TrendChartPoint(label: 'Sel', value: 5),
                  ],
                  monthlyPoints: [
                    TrendChartPoint(label: 'Jan', value: 12),
                    TrendChartPoint(label: 'Feb', value: 20),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(
          find.text('Statistik Tren Pengguna & Aktivitas'),
          findsOneWidget,
        );
        expect(find.text('7 Hari Terakhir'), findsOneWidget);
        expect(find.text('Sen'), findsOneWidget);

        // Ubah dropdown ke bulanan
        await tester.tap(find.text('7 Hari Terakhir'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tahun 2026 (Bulanan)').last);
        await tester.pumpAndSettle();

        expect(find.text('Jan'), findsOneWidget);
        expect(find.text('Feb'), findsOneWidget);
      },
    );
  });
}
