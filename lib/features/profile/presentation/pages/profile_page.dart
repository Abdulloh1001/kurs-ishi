import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/core/currency/currency_cubit.dart';
import 'package:my_app/core/currency/money_formatter.dart';
import 'package:my_app/core/i18n/app_localizations.dart';
import 'package:my_app/core/i18n/locale_cubit.dart';
import 'package:my_app/core/theme/theme_cubit.dart';
import 'package:my_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:my_app/features/cards/presentation/cubit/cards_cubit.dart';
import 'package:my_app/features/cards/presentation/cubit/cards_state.dart';
import 'package:my_app/features/cards/presentation/widgets/add_card_dialog.dart';
import 'package:my_app/features/cards/presentation/widgets/bank_card_widget.dart';
import 'package:my_app/features/cards/presentation/widgets/transfer_dialog.dart';
import 'package:my_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:my_app/features/profile/presentation/cubit/profile_state.dart';
import 'package:my_app/features/tickets/presentation/cubit/tickets_cubit.dart';
import 'package:my_app/features/tickets/presentation/cubit/tickets_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const _teamPool = <String>[
    'Manchester Blue',
    'Madrid Stars',
    'LA Meteors',
    'Boston Legacy',
    'Ice Kings',
    'Polar Bears',
  ];

  @override
  void initState() {
    super.initState();
    context.read<ProfileCubit>().load();
    context.read<TicketsCubit>().refresh();
  }

  Future<void> _pickAvatar() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        return;
      }
      final bytes = result.files.first.bytes;
      if (bytes == null) {
        return;
      }
      if (!mounted) return;
      context.read<ProfileCubit>().updateAvatar(Uint8List.fromList(bytes));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('profile.photoFailed')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final money = moneyFormatterOf(context);

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state.status == ProfileStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            final profile = state.profile;
            if (profile == null) {
              return Center(child: Text(context.tr('profile.noData')));
            }

            return RefreshIndicator(
              onRefresh: () => context.read<ProfileCubit>().load(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF1E1B4B),
                          Color(0xFF4F46E5),
                          Color(0xFFF97316),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _AvatarButton(
                              profileName: profile.name,
                              avatarBytes: profile.avatarBytes,
                              onPick: _pickAvatar,
                              onRemove: profile.avatarBytes != null
                                  ? () => context
                                      .read<ProfileCubit>()
                                      .removeAvatar()
                                  : null,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    profile.email,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  context.read<AuthCubit>().logout(),
                              icon: const Icon(
                                Icons.logout_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        BlocBuilder<CardsCubit, CardsState>(
                          builder: (context, cardsState) {
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.22),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Icon(
                                          Icons.stadium_rounded,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'SPORT_GAMES CARD',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.5,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.22),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: const Text(
                                          'APP WALLET',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    context.tr('cards.balance'),
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                      fontSize: 11,
                                      letterSpacing: 0.8,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    money.formatUsd(
                                      cardsState.sportGamesBalance,
                                    ),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<TicketsCubit, TicketsState>(
                    builder: (context, ticketState) {
                      return Row(
                        children: [
                          _StatCard(
                            icon: Icons.confirmation_number_rounded,
                            color: colors.primary,
                            label: context.tr('profile.tickets'),
                            value: '${ticketState.tickets.length}',
                          ),
                          const SizedBox(width: 12),
                          _StatCard(
                            icon: Icons.favorite_rounded,
                            color: const Color(0xFFEF4444),
                            label: context.tr('profile.teams'),
                            value: '${profile.favoriteTeams.length}',
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  _CardsSection(money: money),
                  const SizedBox(height: 22),
                  Text(
                    context.tr('profile.favoriteTeams'),
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _teamPool.map((team) {
                      final selected = profile.favoriteTeams.contains(team);
                      return FilterChip(
                        label: Text(team),
                        selected: selected,
                        showCheckmark: false,
                        avatar: Icon(
                          selected
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: selected ? colors.primary : colors.onSurfaceVariant,
                        ),
                        onSelected: (_) => context
                            .read<ProfileCubit>()
                            .toggleFavoriteTeam(team),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    context.tr('settings.title'),
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  const _SettingsPanel(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AvatarButton extends StatelessWidget {
  const _AvatarButton({
    required this.profileName,
    required this.avatarBytes,
    required this.onPick,
    required this.onRemove,
  });

  final String profileName;
  final Uint8List? avatarBytes;
  final VoidCallback onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final initials = profileName.isNotEmpty
        ? profileName.characters.first.toUpperCase()
        : '?';
    return GestureDetector(
      onTap: onPick,
      onLongPress: onRemove,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.4),
                width: 2,
              ),
              image: avatarBytes != null
                  ? DecorationImage(
                      image: MemoryImage(avatarBytes!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: avatarBytes == null
                ? Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  )
                : null,
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: Colors.white,
                size: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardsSection extends StatelessWidget {
  const _CardsSection({required this.money});

  final MoneyFormatter money;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<CardsCubit, CardsState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  context.tr('cards.bankCards'),
                  style: theme.textTheme.titleMedium,
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => showAddCardDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(context.tr('cards.addCard')),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (state.bankCards.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant
                        .withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.credit_card_off_rounded),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(context.tr('cards.noCards')),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  for (final card in state.bankCards) ...[
                    BankCardWidget(
                      card: card,
                      money: money,
                      onRemove: () =>
                          _confirmRemove(context, card.id),
                      onTransfer: () =>
                          showTransferDialog(context, preselect: card),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
          ],
        );
      },
    );
  }

  Future<void> _confirmRemove(BuildContext context, String cardId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(dialogCtx.tr('cards.remove')),
        content: Text(dialogCtx.tr('cards.removeConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(dialogCtx.tr('cards.cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogCtx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: Text(dialogCtx.tr('cards.remove')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<CardsCubit>().removeCard(cardId);
    }
  }
}

class _SettingsPanel extends StatelessWidget {
  const _SettingsPanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final language = context.watch<LocaleCubit>().state;
    final themeMode = context.watch<ThemeCubit>().state;
    final currency = context.watch<CurrencyCubit>().state.currency;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SettingRow(
            icon: Icons.language_rounded,
            label: context.tr('settings.language'),
            child: SegmentedButton<AppLanguage>(
              segments: AppLanguage.values
                  .map((lang) => ButtonSegment<AppLanguage>(
                        value: lang,
                        label: Text(lang.nativeLabel),
                      ))
                  .toList(),
              selected: {language},
              onSelectionChanged: (set) {
                context.read<LocaleCubit>().setLanguage(set.first);
              },
              showSelectedIcon: false,
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                textStyle: WidgetStatePropertyAll(
                  theme.textTheme.labelSmall,
                ),
              ),
            ),
          ),
          const Divider(height: 22),
          _SettingRow(
            icon: Icons.brightness_6_rounded,
            label: context.tr('settings.theme'),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto_rounded, size: 16),
                  label: Text(context.tr('settings.themeSystem')),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode_rounded, size: 16),
                  label: Text(context.tr('settings.themeLight')),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_rounded, size: 16),
                  label: Text(context.tr('settings.themeDark')),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (set) {
                context.read<ThemeCubit>().setMode(set.first);
              },
              showSelectedIcon: false,
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                textStyle: WidgetStatePropertyAll(
                  theme.textTheme.labelSmall,
                ),
              ),
            ),
          ),
          const Divider(height: 22),
          _SettingRow(
            icon: Icons.currency_exchange_rounded,
            label: context.tr('settings.currency'),
            child: SegmentedButton<AppCurrency>(
              segments: [
                ButtonSegment<AppCurrency>(
                  value: AppCurrency.uzs,
                  label: Text(context.tr('settings.currencyUZS')),
                ),
                ButtonSegment<AppCurrency>(
                  value: AppCurrency.usd,
                  label: Text(context.tr('settings.currencyUSD')),
                ),
              ],
              selected: {currency},
              onSelectionChanged: (set) {
                context.read<CurrencyCubit>().setCurrency(set.first);
              },
              showSelectedIcon: false,
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                textStyle: WidgetStatePropertyAll(
                  theme.textTheme.labelSmall,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.label,
    required this.child,
  });

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: child,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant.withValues(
                  alpha: 0.4,
                ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w600,
                      color:
                          Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
