import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/presentation/app_header.dart';
import '../../../core/presentation/eyebrow_label.dart';
import '../../../core/presentation/error_message.dart';
import '../../../core/presentation/validators.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme_mode_store.dart';
import '../../../core/theme/theme_provider.dart';
import '../data/account_profile.dart';
import 'profile_controller.dart';

/// Tab Profil (tiket 05): menampilkan nama, email, dan nomor HP Akun
/// dari `GET /users/me`, mengubah nama/nomor HP lewat `PATCH /users/me`,
/// serta logout yang membersihkan sesi lalu kembali ke layar Sign in.
///
/// Redesign-07 (rujukan `akun-riwayat-01.png`): header avatar inisial +
/// email, lalu section ber-eyebrow — Nama (inline edit), Bahasa
/// (segmented ID/EN), Tema (sistem/terang/gelap), dan aksi Keluar.
/// Logika, kontrak API, dan `Key` tidak berubah.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _phone = TextEditingController();

  var _editing = false;
  var _saving = false;
  var _signingOut = false;
  ApiExceptionKind? _saveError;

  @override
  void initState() {
    super.initState();
    // Muat profil saat tab dibuka. Ditunda ke frame berikutnya — Riverpod
    // melarang mengubah provider saat initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(profileControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _displayName.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _startEditing(AccountProfile profile) {
    _displayName.text = profile.displayName;
    _phone.text = profile.noHp ?? '';
    setState(() {
      _editing = true;
      _saveError = null;
    });
  }

  void _cancelEditing() {
    setState(() {
      _editing = false;
      _saveError = null;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final kind = await ref
        .read(profileControllerProvider.notifier)
        .save(
          displayName: _displayName.text.trim(),
          noHp: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
        );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saveError = kind;
      _editing = kind != null;
    });
    if (kind == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.profileSaved)),
      );
    }
  }

  Future<void> _logout() async {
    setState(() => _signingOut = true);
    await ref.read(profileControllerProvider.notifier).logout();
    if (!mounted) return;
    // Sesi sudah dibersihkan: keluar dari shell dan kembali ke Sign in.
    context.go(AppRoutes.signIn);
  }

  String? _validateName(String? value) {
    final l10n = AppLocalizations.of(context)!;
    // Nama tampilan di Profil wajib terisi (ini nama akun yang sudah ada);
    // batas 3–50 tetap satu sumber dengan Sign in (issue 05).
    if ((value?.trim() ?? '').isEmpty) return l10n.profileNameInvalid;
    return validateDisplayName(
      value,
      l10n.profileNameInvalid,
      l10n.profileNameTooLong,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(profileControllerProvider);

    return Scaffold(
      appBar: AppHeader(title: l10n.navProfile),
      body: switch (state) {
        ProfileLoading() => const Center(child: CircularProgressIndicator()),
        ProfileFailed(:final kind) => Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ErrorMessage(apiErrorText(kind, l10n)),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () =>
                      ref.read(profileControllerProvider.notifier).load(),
                  child: Text(l10n.profileRetry),
                ),
              ],
            ),
          ),
        ),
        ProfileReady(:final profile) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            if (_editing)
              _EditForm(
                formKey: _formKey,
                name: _displayName,
                phone: _phone,
                email: profile.email,
                saving: _saving,
                saveError: _saveError,
                onSave: _save,
                onCancel: _cancelEditing,
                nameValidator: _validateName,
                phoneValidator: (value) =>
                    validatePhone(value, l10n.profilePhoneInvalid),
              )
            else ...[
              _ProfileHeader(profile: profile),
              const SizedBox(height: 32),
              _NameSection(
                profile: profile,
                onEdit: _signingOut ? null : () => _startEditing(profile),
              ),
              const SizedBox(height: 24),
              const _LanguageSettings(),
              const SizedBox(height: 24),
              const _ThemeSettings(),
              const SizedBox(height: 24),
              // Section Keluar juga ber-eyebrow sesuai pola redesign-07.
              EyebrowLabel(l10n.profileLogout),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _signingOut ? null : _logout,
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                ),
                child: Text(
                  _signingOut ? l10n.profileLoggingOut : l10n.profileLogout,
                ),
              ),
            ],
          ],
        ),
      },
    );
  }
}

/// Header redesign-07: avatar inisial dari Nama tampilan + email di bawah
/// (email tidak dapat diubah lewat API). Nama tampil di section Nama.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final AccountProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: CircleAvatar(
            radius: 44,
            backgroundColor: scheme.primaryContainer,
            foregroundColor: scheme.onPrimaryContainer,
            child: profile.displayName.isEmpty
                ? const Icon(Icons.person, size: 36)
                : Text(
                    profile.displayName.characters.first.toUpperCase(),
                    style: theme.textTheme.displaySmall,
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          profile.email,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Section Nama (inline edit): nilai Nama + nomor HP sebagai blok baca,
/// tombol edit membuka form inline menggantikan seluruh blok baca.
class _NameSection extends StatelessWidget {
  const _NameSection({required this.profile, required this.onEdit});

  final AccountProfile profile;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final phone = profile.noHp;
    final phoneValue = (phone == null || phone.isEmpty)
        ? l10n.profilePhoneEmpty
        : phone;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EyebrowLabel(l10n.profileNameLabel),
        const SizedBox(height: 6),
        Text(
          profile.displayName.isEmpty
              ? l10n.profileNameEmpty
              : profile.displayName,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        EyebrowLabel(l10n.profilePhoneLabel),
        const SizedBox(height: 6),
        Text(
          phoneValue,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.tonal(onPressed: onEdit, child: Text(l10n.profileEdit)),
      ],
    );
  }
}

/// Pengaturan bahasa (tiket 15): segmented ID/EN langsung mengubah locale
/// aplikasi dan disimpan lewat [LocaleController]. `Key` lama
/// `languageOptionId`/`languageOptionEn` dipertahankan.
class _LanguageSettings extends ConsumerWidget {
  const _LanguageSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EyebrowLabel(l10n.changeLanguage),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          // `Key` lama languageOptionId/En dipertahankan pada label —
          // ButtonSegment tidak menerima key langsung; ketukan pada label
          // tetap jatuh ke segmen yang sama.
          segments: [
            ButtonSegment<String>(
              value: 'id',
              label: Text('ID', key: const Key('languageOptionId')),
            ),
            ButtonSegment<String>(
              value: 'en',
              label: Text('EN', key: const Key('languageOptionEn')),
            ),
          ],
          selected: {locale.languageCode},
          onSelectionChanged: (selection) async {
            final code = selection.first;
            final saved = await ref
                .read(localeControllerProvider.notifier)
                .setLocale(Locale(code));
            if (!saved && context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(l10n.errorRequest)));
            }
          },
        ),
      ],
    );
  }
}

/// Pengaturan tema (redesign-07): segmented sistem/terang/gelap yang
/// mengubah `MaterialApp.themeMode` lewat [ThemeController] dan
/// dipersistenkan di seam storage.
class _ThemeSettings extends ConsumerWidget {
  const _ThemeSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final themeMode = ref.watch(themeControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EyebrowLabel(l10n.profileTheme),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: [
            ButtonSegment<String>(
              value: 'system',
              label: Text(
                l10n.profileThemeSystem,
                key: const Key('themeOptionSystem'),
              ),
            ),
            ButtonSegment<String>(
              value: 'light',
              label: Text(
                l10n.profileThemeLight,
                key: const Key('themeOptionLight'),
              ),
            ),
            ButtonSegment<String>(
              value: 'dark',
              label: Text(
                l10n.profileThemeDark,
                key: const Key('themeOptionDark'),
              ),
            ),
          ],
          selected: {themeModeToStorage(themeMode)},
          onSelectionChanged: (selection) async {
            final mode = themeModeFromStorage(selection.first);
            if (mode == null) return;
            final saved = await ref
                .read(themeControllerProvider.notifier)
                .setMode(mode);
            if (!saved && context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(l10n.errorRequest)));
            }
          },
        ),
      ],
    );
  }
}

/// Form edit nama & nomor HP. Email ditampilkan tetapi tidak dapat diubah
/// (PATCH /users/me hanya menerima field wire `username` untuk Nama
/// tampilan dan `no_hp`).
class _EditForm extends StatelessWidget {
  const _EditForm({
    required this.formKey,
    required this.name,
    required this.phone,
    required this.email,
    required this.saving,
    required this.saveError,
    required this.onSave,
    required this.onCancel,
    required this.nameValidator,
    required this.phoneValidator,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController name;
  final TextEditingController phone;
  final String email;
  final bool saving;
  final ApiExceptionKind? saveError;
  final VoidCallback onSave;
  final VoidCallback onCancel;
  final FormFieldValidator<String> nameValidator;
  final FormFieldValidator<String> phoneValidator;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EyebrowLabel(l10n.profileNameLabel),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('profileNameField'),
            controller: name,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.profileNameLabel,
              border: const OutlineInputBorder(),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: theme.colorScheme.primary,
                  width: 2,
                ),
              ),
            ),
            validator: nameValidator,
          ),
          const SizedBox(height: 12),
          TextFormField(
            // Email hanya informasi — kontrak API tidak menerima perubahan.
            initialValue: email,
            enabled: false,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: l10n.profileEmailLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('profilePhoneField'),
            controller: phone,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              // Aturan karakter sama dengan validator nomor HP.
              FilteringTextInputFormatter.allow(phoneAllowedCharacters),
            ],
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.profilePhoneLabel,
              border: const OutlineInputBorder(),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: theme.colorScheme.primary,
                  width: 2,
                ),
              ),
            ),
            validator: phoneValidator,
          ),
          const SizedBox(height: 16),
          if (saveError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ErrorMessage(apiErrorText(saveError!, l10n)),
            ),
          FilledButton(
            onPressed: saving ? null : onSave,
            child: Text(saving ? l10n.profileSaving : l10n.profileSave),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: saving ? null : onCancel,
            child: Text(l10n.profileCancel),
          ),
        ],
      ),
    );
  }
}
