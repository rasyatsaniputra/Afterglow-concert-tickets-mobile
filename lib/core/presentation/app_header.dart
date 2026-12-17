import 'dart:ui';

import 'package:flutter/material.dart';

import 'afterglow_wordmark.dart';
import 'eyebrow_label.dart';

/// Header glass Afterglow (redesign-08): `PreferredSizeWidget` dipasang
/// lewat `Scaffold.appBar`. Konten 64dp + safe area.
///
/// Varian:
/// - Default: judul teks + opsional `eyebrow` mono + `leading` default
///   back button bila bisa pop.
/// - Root (`useWordmark: true`): wordmark Afterglow di kiri, tanpa back.
/// - Floating (`floating: true`): transparan di atas poster hero; blur
///   muncul setelah `scrolledUnder` disetel `true`.
///
/// Semua warna dari `Theme.of(context)` — tanpa hardcode.
class AppHeader extends StatefulWidget implements PreferredSizeWidget {
  const AppHeader({
    this.title,
    this.eyebrow,
    this.leading,
    this.actions = const [],
    this.useWordmark = false,
    this.floating = false,
    this.scrollController,
    this.bottom,
    super.key,
  });

  /// Teks judul layar. Diabaikan bila `useWordmark` true.
  final String? title;

  /// Label eyebrow mono opsional di atas judul.
  final String? eyebrow;

  /// Widget leading opsional. Bila null: back button saat bisa pop,
  /// wordmark saat `useWordmark` true, kosong saat layar root non-wordmark.
  final Widget? leading;

  /// Aksi di kanan header.
  final List<Widget> actions;

  /// Widget Afterglow di kiri alih-alih judul — untuk layar root.
  final bool useWordmark;

  /// Mode floating di atas poster hero: latar transparan awalnya, blur
  /// muncul setelah konten bergulir melewati threshold.
  final bool floating;

  /// Controller gulir opsional untuk mode floating — mengamati posisi
  /// scroll untuk mengaktifkan blur. Bila null, `scrolledUnder` dapat
  /// diatur via `NotificationListener<ScrollNotification>` (lihat
  /// `AppHeaderScrollListener`).
  final ScrollController? scrollController;

  /// Widget bawah opsional (mis. TabBar) yang ditempel di bawah konten
  /// header. Ketika ada, `preferredSize` bertambah sesuai tinggi `bottom`.
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize {
    final bottomHeight = bottom?.preferredSize.height ?? 0;
    return Size.fromHeight(kHeaderContentHeight + bottomHeight);
  }

  @override
  State<AppHeader> createState() => AppHeaderState();
}

/// Tinggi konten header (64dp) — safe area ditangani
/// `MediaQuery.of(context).padding.top` di render.
const double kHeaderContentHeight = 64.0;

/// State publik [AppHeader] — diekspos agar `AppHeaderScrollListener`
/// dapat memanggil [setScrolledUnder] lewat `GlobalKey<AppHeaderState>`.
/// Nama publik sengaja menyimpang dari konvensi `_State` privat karena
/// dibutuhkan akses lintas layar — lihat penggunaan di
/// `AppHeaderScrollListener`.
class AppHeaderState extends State<AppHeader> {
  bool _scrolledUnder = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController?.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(AppHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_onScroll);
      widget.scrollController?.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final controller = widget.scrollController;
    if (controller == null || !controller.hasClients) return;
    final scrolled = controller.offset > 1.0;
    if (scrolled != _scrolledUnder) {
      setState(() => _scrolledUnder = scrolled);
    }
  }

  /// Dipanggil oleh `AppHeaderScrollListener` ketika notifikasi scroll
  /// tiba dari luar widget — misalnya CustomScrollView tanpa controller.
  void setScrolledUnder(bool value) {
    if (value != _scrolledUnder) {
      setState(() => _scrolledUnder = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final topPadding = MediaQuery.of(context).padding.top;
    final totalHeight = kHeaderContentHeight + topPadding;

    // Transisi: floating transparan → glass blur saat scroll, atau non-
    // floating selalu glass blur ringan. Latar surface aktif saat scrolled.
    final showBlur = widget.floating ? _scrolledUnder : true;
    final showSurface = _scrolledUnder;

    final borderRadius = BorderRadius.vertical(
      bottom: Radius.circular(widget.floating && !_scrolledUnder ? 0 : 20),
    );

    Widget header = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: showSurface
            ? scheme.surface.withValues(alpha: 0.92)
            : (widget.floating
                ? Colors.transparent
                : scheme.surface.withValues(alpha: 0.80)),
        borderRadius: borderRadius,
        border: showSurface
            ? Border(
                bottom: BorderSide(
                  color: scheme.outlineVariant,
                  width: 0.5,
                ),
              )
            : null,
      ),
      child: SizedBox(
        height: totalHeight,
        child: Padding(
          padding: EdgeInsets.only(top: topPadding),
          child: _HeaderContent(
            title: widget.title,
            eyebrow: widget.eyebrow,
            leading: widget.leading,
            actions: widget.actions,
            useWordmark: widget.useWordmark,
            floating: widget.floating,
            scrolledUnder: _scrolledUnder,
            scheme: scheme,
            textTheme: textTheme,
          ),
        ),
      ),
    );

    if (showBlur) {
      header = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: header,
        ),
      );
    }

    // Jika `bottom` ada: susun konten header + widget bawah secara vertikal.
    if (widget.bottom != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          header,
          widget.bottom!,
        ],
      );
    }

    return header;
  }
}

class _HeaderContent extends StatelessWidget {
  const _HeaderContent({
    required this.title,
    required this.eyebrow,
    required this.leading,
    required this.actions,
    required this.useWordmark,
    required this.floating,
    required this.scrolledUnder,
    required this.scheme,
    required this.textTheme,
  });

  final String? title;
  final String? eyebrow;
  final Widget? leading;
  final List<Widget> actions;
  final bool useWordmark;
  final bool floating;
  final bool scrolledUnder;
  final ColorScheme scheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.maybeOf(context);
    final canPop = navigator?.canPop() ?? false;

    Widget? leadingWidget = leading;
    if (leadingWidget == null) {
      if (useWordmark) {
        // Layar root: wordmark di kiri, tanpa back.
        leadingWidget = Padding(
          padding: const EdgeInsets.only(left: 16),
          child: AfterglowWordmark(
            key: const Key('appHeaderWordmark'),
            height: 28,
            color: scheme.onSurface,
          ),
        );
      } else if (canPop) {
        leadingWidget = IconButton(
          key: const Key('appHeaderBackButton'),
          icon: Icon(
            Icons.arrow_back,
            color: (floating && !scrolledUnder)
                ? scheme.onInverseSurface
                : scheme.onSurface,
          ),
          onPressed: () => navigator?.pop(),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        );
      }
    }

    final iconColor = (floating && !scrolledUnder)
        ? scheme.onInverseSurface
        : scheme.onSurface;

    // Aksi dibungkus IconButtonTheme agar warna mengikuti mode floating.
    final themedActions = actions.isEmpty
        ? const <Widget>[]
        : [
            IconTheme(
              data: IconThemeData(color: iconColor),
              child: Row(mainAxisSize: MainAxisSize.min, children: actions),
            ),
          ];

    if (useWordmark) {
      // Layout root: wordmark kiri, aksi kanan dalam Row penuh.
      return Row(
        children: [
          leadingWidget!,
          const Spacer(),
          ...themedActions,
          if (actions.isNotEmpty) const SizedBox(width: 4),
        ],
      );
    }

    return NavigationToolbar(
      leading: leadingWidget,
      middle: _TitleMiddle(
        title: title,
        eyebrow: eyebrow,
        scheme: scheme,
        textTheme: textTheme,
        floating: floating,
        scrolledUnder: scrolledUnder,
      ),
      trailing: themedActions.isEmpty
          ? null
          : Row(mainAxisSize: MainAxisSize.min, children: themedActions),
      centerMiddle: false,
    );
  }
}

class _TitleMiddle extends StatelessWidget {
  const _TitleMiddle({
    required this.title,
    required this.eyebrow,
    required this.scheme,
    required this.textTheme,
    required this.floating,
    required this.scrolledUnder,
  });

  final String? title;
  final String? eyebrow;
  final ColorScheme scheme;
  final TextTheme textTheme;
  final bool floating;
  final bool scrolledUnder;

  @override
  Widget build(BuildContext context) {
    final titleText = title;
    if (titleText == null && eyebrow == null) return const SizedBox.shrink();

    final titleColor = (floating && !scrolledUnder)
        ? scheme.onInverseSurface
        : scheme.onSurface;

    if (eyebrow != null && titleText != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EyebrowLabel(eyebrow!, color: titleColor.withValues(alpha: 0.7)),
          Text(
            titleText,
            style: textTheme.titleLarge?.copyWith(color: titleColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
    }

    if (eyebrow != null) {
      return EyebrowLabel(eyebrow!, color: titleColor.withValues(alpha: 0.7));
    }

    return Text(
      titleText!,
      style: textTheme.titleLarge?.copyWith(color: titleColor),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// `NotificationListener` pembungkus yang menyambungkan notifikasi scroll
/// dari turunan ke `AppHeader` yang menggunakan `GlobalKey`.
///
/// Contoh penggunaan di layar detail event (floating mode):
/// ```dart
/// final _headerKey = GlobalKey<AppHeaderState>();
/// // ...
/// AppHeaderScrollListener(
///   headerKey: _headerKey,
///   posterHeight: 240,
///   child: ListView(children: [...]),
/// )
/// ```
class AppHeaderScrollListener extends StatelessWidget {
  const AppHeaderScrollListener({
    required this.headerKey,
    required this.child,
    this.threshold = 0,
    super.key,
  });

  /// Key ke `AppHeaderState` agar bisa memanggil `setScrolledUnder`.
  final GlobalKey<AppHeaderState> headerKey;

  /// Tinggi area di atas konten (mis. poster) yang belum mengaktifkan blur.
  /// Blur muncul setelah scroll melampaui threshold ini.
  final double threshold;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis != Axis.vertical) return false;
        final scrolled = notification.metrics.pixels > threshold;
        headerKey.currentState?.setScrolledUnder(scrolled);
        return false;
      },
      child: child,
    );
  }
}
