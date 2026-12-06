import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/login.dart';
import 'package:frontend/register.dart';
import 'package:frontend/storefront.dart';

void main() {
  testWidgets('storefront requires a signed-in user', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StorefrontPage()));
    expect(find.text('Silakan login untuk melanjutkan.'), findsOneWidget);
  });

  testWidgets('register form fits and does not scroll', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('BOTANIQUÉ'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    final titlePosition = tester.getTopLeft(find.text('Create Account'));

    await tester.dragFrom(const Offset(300, 30), const Offset(0, -250));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('Create Account')), titlePosition);
    expect(tester.takeException(), isNull);

    final originalSize = tester.view.physicalSize;
    final originalDevicePixelRatio = tester.view.devicePixelRatio;
    addTearDown(() {
      tester.view.physicalSize = originalSize;
      tester.view.devicePixelRatio = originalDevicePixelRatio;
    });
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    await tester.pumpAndSettle();

    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final fullLayoutTitlePosition = tester.getTopLeft(
      find.text('Create Account'),
    );
    await tester.dragFrom(const Offset(300, 30), const Offset(0, -250));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Create Account')),
      fullLayoutTitlePosition,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('login header has no back button', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.pumpAndSettle();

    expect(find.text('BOTANIQUÉ'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
  });

  testWidgets('register layout stays fixed when keyboard opens', (
    tester,
  ) async {
    final originalInsets = tester.view.viewInsets;
    addTearDown(() => tester.view.viewInsets = originalInsets);
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));
    await tester.pumpAndSettle();
    final titlePosition = tester.getTopLeft(find.text('Create Account'));

    await tester.tap(find.byType(TextField).first);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('Create Account')), titlePosition);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login layout stays fixed when keyboard opens', (tester) async {
    final originalInsets = tester.view.viewInsets;
    addTearDown(() => tester.view.viewInsets = originalInsets);
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.pumpAndSettle();
    final titlePosition = tester.getTopLeft(find.text('Welcome Back!'));

    await tester.tap(find.byType(TextField).first);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('Welcome Back!')), titlePosition);
    expect(tester.takeException(), isNull);
  });
}
