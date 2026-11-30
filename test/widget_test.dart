import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Tambah Pengalaman and Tambah Proyek require login first', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.ensureVisible(find.text('Tambah Pengalaman'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Pengalaman'));
    await tester.pumpAndSettle();

    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Tambah Proyek'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Proyek'));
    await tester.pumpAndSettle();

    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('Experience form validates required fields', (tester) async {
    final apiClient = ApiClient();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: apiClient),
          ChangeNotifierProvider<AuthState>(
            create: (_) => AuthState(apiClient, initialToken: 'test-token'),
          ),
        ],
        child: const MaterialApp(home: ExperienceFormPage()),
      ),
    );

    expect(find.text('Judul'), findsOneWidget);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Judul wajib diisi.'), findsOneWidget);
    expect(find.text('Deskripsi wajib diisi.'), findsOneWidget);
  });

  testWidgets('drawer opens Experience and Home returns to the main page', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Lihat Pengalaman'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Koleksi pengalaman kosong'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Home')),
    );
    await tester.pumpAndSettle();
    expect(find.text('NPM'), findsOneWidget);
  });

  testWidgets('list pages show empty states without SnackBars', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.ensureVisible(find.text('Lihat Proyek'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat Proyek'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Koleksi proyek kosong'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Lihat Pengalaman'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Koleksi pengalaman kosong'), findsOneWidget);
  });
}
