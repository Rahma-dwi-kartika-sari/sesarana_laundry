import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/screens/login_page.dart';
import 'package:mobile/screens/register_page.dart';

void main() {
  testWidgets('login page opens the customer registration form', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.ensureVisible(find.text('Belum punya akun? Daftar'));
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterPage), findsOneWidget);
    expect(find.text('Buat Akun'), findsOneWidget);
  });

  testWidgets(
    'registration form validates required fields and password match',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

      await tester.ensureVisible(find.text('Daftar'));
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();

      expect(find.text('Nama wajib diisi.'), findsOneWidget);
      expect(find.text('Nomor HP wajib diisi.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Nama Pengguna');
      await tester.enterText(find.byType(TextFormField).at(1), '081234567890');
      await tester.enterText(find.byType(TextFormField).at(3), 'password1');
      await tester.enterText(find.byType(TextFormField).at(4), 'password2');

      await tester.ensureVisible(find.text('Daftar'));
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();

      expect(find.text('Konfirmasi password tidak sama.'), findsOneWidget);
    },
  );
}
