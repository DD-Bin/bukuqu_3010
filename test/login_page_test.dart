import 'package:bukuqu_3010/pages/login_page.dart';
import 'package:bukuqu_3010/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

Widget buildLogin(FakeAuthService auth) {
  return Provider<AuthService>.value(
    value: auth,
    child: const MaterialApp(home: LoginPage()),
  );
}

Future<void> fillAndSubmit(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Password'),
    password,
  );
  await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Form kosong menampilkan pesan validasi', (tester) async {
    await tester.pumpWidget(buildLogin(FakeAuthService()));

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
  });

  testWidgets('Password salah menampilkan pesan error', (tester) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(buildLogin(auth));

    await fillAndSubmit(
      tester,
      email: 'dede@unand.ac.id',
      password: 'salah',
    );

    expect(find.text('Email atau password salah.'), findsOneWidget);
    expect(auth.currentEmail, isNull);
  });

  testWidgets('Password benar membuat user masuk', (tester) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(buildLogin(auth));

    await fillAndSubmit(
      tester,
      email: 'dede@unand.ac.id',
      password: 'rahasia123',
    );

    expect(auth.currentEmail, 'dede@unand.ac.id');
    expect(find.text('Email atau password salah.'), findsNothing);
  });

  testWidgets('Daftar: konfirmasi password yang berbeda ditolak',
      (tester) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(buildLogin(auth));

    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pump();
    expect(find.widgetWithText(TextFormField, 'Konfirmasi password'),
        findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'dede@unand.ac.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'rahasia123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Konfirmasi password'),
      'rahasia999',
    );
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pump();

    expect(find.text('Password tidak sama'), findsOneWidget);
    expect(auth.currentEmail, isNull);
  });
}
