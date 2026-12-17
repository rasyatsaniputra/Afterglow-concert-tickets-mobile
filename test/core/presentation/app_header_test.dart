import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afterglow_mobile/core/presentation/app_header.dart';
import 'package:afterglow_mobile/core/presentation/afterglow_wordmark.dart';
import 'package:afterglow_mobile/core/theme/app_theme.dart';

/// Widget test AppHeader (redesign-08): seam perilaku luar komponen —
/// judul/eyebrow/actions tampil, back pada layar bertingkat, wordmark
/// pada varian root, transisi latar saat scroll.
///
/// Prior art: `core_components_test.dart`, `splash_screen_test.dart`.
void main() {
  Widget _wrap({
    required Widget child,
    ThemeData? theme,
    bool canPop = false,
  }) {
    return MaterialApp(
      theme: theme ?? AppTheme.dark,
      home: Builder(
        builder: (context) {
          if (canPop) {
            return Navigator(
              onGenerateRoute: (settings) => MaterialPageRoute(
                builder: (_) => Scaffold(
                  appBar: AppBar(),
                  body: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => child),
                    ),
                    child: const Text('open'),
                  ),
                ),
              ),
            );
          }
          return Scaffold(
            appBar: AppHeader(
              title: 'Judul',
            ),
            body: const SizedBox(),
          );
        },
      ),
    );
  }

  // Pembantu: pump header dalam Scaffold sederhana.
  Future<void> pumpHeader(
    WidgetTester tester,
    AppHeader header, {
    ThemeData? theme,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.dark,
        home: Scaffold(appBar: header, body: const SizedBox()),
      ),
    );
  }

  testWidgets('judul tampil di header', (tester) async {
    await pumpHeader(
      tester,
      const AppHeader(title: 'Detail Event'),
    );
    expect(find.text('Detail Event'), findsOneWidget);
  });

  testWidgets('eyebrow mono tampil di atas judul', (tester) async {
    await pumpHeader(
      tester,
      const AppHeader(title: 'Judul Layar', eyebrow: 'sub label'),
    );
    // EyebrowLabel menerapkan toUpperCase().
    expect(find.text('SUB LABEL'), findsOneWidget);
    expect(find.text('Judul Layar'), findsOneWidget);
  });

  testWidgets('actions tampil di kanan header', (tester) async {
    var tapped = false;
    await pumpHeader(
      tester,
      AppHeader(
        title: 'Layar',
        actions: [
          IconButton(
            key: const Key('testAction'),
            icon: const Icon(Icons.tune),
            onPressed: () => tapped = true,
          ),
        ],
      ),
    );
    expect(find.byKey(const Key('testAction')), findsOneWidget);
    await tester.tap(find.byKey(const Key('testAction')));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets('back button muncul saat layar bisa pop', (tester) async {
    // Navigasi ke layar dengan back tersedia.
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        onGenerateRoute: (settings) {
          if (settings.name == '/second') {
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: const AppHeader(title: 'Layar Kedua'),
                body: const SizedBox(),
              ),
            );
          }
          return MaterialPageRoute(
            builder: (ctx) => Scaffold(
              body: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pushNamed('/second'),
                child: const Text('buka'),
              ),
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('appHeaderBackButton')), findsOneWidget);
  });

  testWidgets('tidak ada back button di layar root (tidak bisa pop)', (
    tester,
  ) async {
    await pumpHeader(tester, const AppHeader(title: 'Home'));
    expect(find.byKey(const Key('appHeaderBackButton')), findsNothing);
  });

  testWidgets('useWordmark: wordmark tampil, tanpa back button', (
    tester,
  ) async {
    await pumpHeader(tester, const AppHeader(useWordmark: true));
    expect(find.byKey(const Key('appHeaderWordmark')), findsOneWidget);
    expect(find.byType(AfterglowWordmark), findsOneWidget);
    expect(find.byKey(const Key('appHeaderBackButton')), findsNothing);
  });

  testWidgets('useWordmark dengan actions: wordmark kiri, aksi kanan', (
    tester,
  ) async {
    await pumpHeader(
      tester,
      AppHeader(
        useWordmark: true,
        actions: [
          IconButton(
            key: const Key('actionA'),
            icon: const Icon(Icons.bookmark_border),
            onPressed: () {},
          ),
        ],
      ),
    );
    expect(find.byKey(const Key('appHeaderWordmark')), findsOneWidget);
    expect(find.byKey(const Key('actionA')), findsOneWidget);
  });

  testWidgets('light theme: render tanpa error', (tester) async {
    await pumpHeader(
      tester,
      const AppHeader(title: 'Light Mode'),
      theme: AppTheme.light,
    );
    expect(find.text('Light Mode'), findsOneWidget);
  });

  testWidgets(
    'scroll transition: latar berubah setelah ScrollController melampaui threshold',
    (tester) async {
      final controller = ScrollController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            appBar: AppHeader(
              key: const Key('scrollHeader'),
              title: 'Layar Scroll',
              scrollController: controller,
            ),
            body: ListView.builder(
              controller: controller,
              itemCount: 50,
              itemBuilder: (_, i) => ListTile(title: Text('Item $i')),
            ),
          ),
        ),
      );

      // Sebelum scroll: tidak ada surface border (AnimatedContainer dengan
      // border null).
      final borderBefore = _headerBorder(tester);
      expect(borderBefore, isNull);

      // Scroll melewati threshold 1px.
      controller.jumpTo(50);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      // Setelah scroll: border hairline outlineVariant muncul.
      final borderAfter = _headerBorder(tester);
      expect(borderAfter, isNotNull);
    },
  );

  testWidgets(
    'floating mode: transparan sebelum scroll, blur muncul setelah scroll',
    (tester) async {
      final controller = ScrollController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            appBar: AppHeader(
              title: 'Floating',
              floating: true,
              scrollController: controller,
            ),
            body: ListView.builder(
              controller: controller,
              itemCount: 50,
              itemBuilder: (_, i) => ListTile(title: Text('Item $i')),
            ),
          ),
        ),
      );

      // Sebelum scroll: tidak ada BackdropFilter.
      expect(find.byType(BackdropFilter), findsNothing);

      controller.jumpTo(50);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Setelah scroll: BackdropFilter aktif.
      expect(find.byType(BackdropFilter), findsOneWidget);
    },
  );
}

/// Mencari border bawah dari `AnimatedContainer` terluar header.
Border? _headerBorder(WidgetTester tester) {
  final containers = tester.widgetList<AnimatedContainer>(
    find.byType(AnimatedContainer),
  );
  for (final c in containers) {
    final decoration = c.decoration;
    if (decoration is BoxDecoration && decoration.border != null) {
      return decoration.border as Border?;
    }
  }
  return null;
}
