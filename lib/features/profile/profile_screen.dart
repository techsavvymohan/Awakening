import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers/user_provider.dart';
import '../../core/router/app_router.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Local providers
// ─────────────────────────────────────────────────────────────────────────────
final _selectedAvatarProvider = StateProvider<int>((ref) => 0);
final _notificationsEnabledProvider = StateProvider<bool>((ref) => true);
final _reminderHourProvider = StateProvider<int>((ref) => 8);
final _selectedThemeProvider = StateProvider<int>((ref) => 0);

// ─────────────────────────────────────────────────────────────────────────────
// Avatar presets
// ─────────────────────────────────────────────────────────────────────────────
const _avatarColors = [
  kNeonBlue, kNeonViolet, kGoldAccent,
  kSuccessGreen, kDangerRed, kNeonPurple,
];
const _avatarIcons = [
  Icons.person, Icons.face, Icons.self_improvement,
  Icons.military_tech, Icons.sports_martial_arts, Icons.star,
];

// ─────────────────────────────────────────────────────────────────────────────
// Profile Screen
// ─────────────────────────────────────────────────────────────────────────────
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final selectedAvatar = ref.watch(_selectedAvatarProvider);
    final notificationsOn = ref.watch(_notificationsEnabledProvider);
    final selectedTheme = ref.watch(_selectedThemeProvider);

    return Scaffold(
      backgroundColor: kBgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileHeader(context, user, selectedAvatar),
              const SizedBox(height: AppSpacing.lg),
              _buildStatsRow(user),
              const SizedBox(height: AppSpacing.lg),
              _buildJourneyTimeline(user),
              const SizedBox(height: AppSpacing.lg),
              _buildSubscriptionSection(user),
              const SizedBox(height: AppSpacing.lg),
              _buildSettingsSection(
                context,
                notificationsOn: notificationsOn,
                selectedTheme: selectedTheme,
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildResetButton(context),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  // ── Profile Header ─────────────────────────────────────────────────────────
  Widget _buildProfileHeader(BuildContext context, user, int selectedAvatar) {
    final avatarColor = _avatarColors[selectedAvatar];
    final avatarIcon = _avatarIcons[selectedAvatar];

    return Column(
      children: [
        Center(
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              GestureDetector(
                onTap: () => _showAvatarPicker(context),
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                        colors: [avatarColor, kNeonViolet]),
                  ),
                  padding: const EdgeInsets.all(3),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: kBgCard,
                      shape: BoxShape.circle,
                    ),
                    child:
                        Icon(avatarIcon, color: avatarColor, size: 38),
                  ),
                ),
              ).animate().scale(
                    begin: const Offset(0.8, 0.8),
                    duration: 500.ms,
                    curve: Curves.easeOutBack,
                  ),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: kNeonBlue,
                  shape: BoxShape.circle,
                  border: Border.all(color: kBgPrimary, width: 2),
                ),
                child:
                    const Icon(Icons.edit, size: 12, color: Colors.white),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        // Tappable username
        GestureDetector(
          onTap: () => _showRenameDialog(context, user.name),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                user.name,
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 20,
                  color: kTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.edit, color: kTextSecondary, size: 14),
            ],
          ),
        ).animate().fadeIn(duration: 500.ms, delay: 200.ms),

        const SizedBox(height: 6),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [kNeonViolet, kNeonPurple]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: kNeonViolet.withOpacity(0.3), blurRadius: 10),
            ],
          ),
          child: Text(
            user.rank.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ).animate().fadeIn(duration: 500.ms, delay: 300.ms),

        const SizedBox(height: 6),

        Text(
          'Joined ${DateFormat('MMM yyyy').format(user.createdAt)}',
          style: const TextStyle(
            fontFamily: 'Rajdhani',
            fontSize: 13,
            color: kTextSecondary,
          ),
        ).animate().fadeIn(duration: 500.ms, delay: 350.ms),
      ],
    );
  }

  Future<void> _showAvatarPicker(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: kBgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Consumer(builder: (_, ref, __) {
        final selected = ref.watch(_selectedAvatarProvider);
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CHOOSE AVATAR',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 14,
                  color: kTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(
                  _avatarColors.length,
                  (i) => GestureDetector(
                    onTap: () {
                      ref.read(_selectedAvatarProvider.notifier).state = i;
                      Navigator.pop(ctx);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _avatarColors[i].withOpacity(0.15),
                        border: Border.all(
                          color: selected == i
                              ? _avatarColors[i]
                              : kCardBorder,
                          width: selected == i ? 2.5 : 1.5,
                        ),
                        boxShadow: selected == i
                            ? [
                                BoxShadow(
                                  color:
                                      _avatarColors[i].withOpacity(0.4),
                                  blurRadius: 10,
                                )
                              ]
                            : [],
                      ),
                      child: Icon(
                        _avatarIcons[i],
                        color: _avatarColors[i],
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _showRenameDialog(BuildContext context, String currentName) async {
    final controller = TextEditingController(text: currentName);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kBgCard,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'RENAME',
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 16,
            color: kTextPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(
              color: kTextPrimary,
              fontFamily: 'Rajdhani',
              fontSize: 16),
          cursorColor: kNeonBlue,
          decoration: InputDecoration(
            hintText: 'Enter new name',
            hintStyle: const TextStyle(color: kTextSecondary),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: kCardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: kNeonBlue),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL',
                style: TextStyle(
                    color: kTextSecondary,
                    fontFamily: 'Orbitron',
                    fontSize: 11)),
          ),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                ref.read(userProvider.notifier).setName(name);
              }
              Navigator.pop(ctx);
            },
            child: const Text('SAVE',
                style: TextStyle(
                    color: kNeonBlue,
                    fontFamily: 'Orbitron',
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  // ── Quick stats row ────────────────────────────────────────────────────────
  Widget _buildStatsRow(user) {
    final items = [
      {'label': 'Level', 'value': '${user.level}'},
      {'label': 'Quests', 'value': '${user.totalQuestsCompleted}'},
      {'label': 'Best Streak', 'value': '${user.streakDays}d'},
    ];

    return Row(
      children: items.map((item) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding:
                const EdgeInsets.symmetric(vertical: AppSpacing.md),
            decoration: BoxDecoration(
              color: kBgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kCardBorder),
            ),
            child: Column(
              children: [
                Text(
                  item['value']!,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 22,
                    color: kNeonBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item['label']!,
                  style: const TextStyle(
                    fontFamily: 'Rajdhani',
                    fontSize: 12,
                    color: kTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    ).animate().fadeIn(duration: 500.ms, delay: 300.ms);
  }

  // ── Journey Timeline ───────────────────────────────────────────────────────
  Widget _buildJourneyTimeline(user) {
    final events = [
      {
        'label': 'Journey Started',
        'detail': DateFormat('MMM d, yyyy').format(user.createdAt),
        'color': kNeonBlue,
        'icon': Icons.flag,
      },
      {
        'label': 'Level 2 Achieved',
        'detail': user.level >= 2 ? 'Unlocked' : 'Not yet',
        'color': user.level >= 2 ? kNeonViolet : kTextSecondary,
        'icon': Icons.trending_up,
      },
      {
        'label': 'Streak Record',
        'detail': '${user.streakDays} days',
        'color': user.streakDays > 0 ? kGoldAccent : kTextSecondary,
        'icon': Icons.local_fire_department,
      },
      {
        'label': 'Quests Completed',
        'detail': '${user.totalQuestsCompleted} total',
        'color': kSuccessGreen,
        'icon': Icons.check_circle_outline,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: 'JOURNEY TIMELINE'),
        const SizedBox(height: AppSpacing.sm),
        ...events.asMap().entries.map((entry) {
          final i = entry.key;
          final e = entry.value;
          final color = e['color'] as Color;
          final isLast = i == events.length - 1;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Line + dot
              Column(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 1.5),
                    ),
                    child: Icon(e['icon'] as IconData,
                        color: color, size: 14),
                  ),
                  if (!isLast)
                    Container(
                      width: 1.5,
                      height: 32,
                      color: kCardBorder,
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e['label'] as String,
                        style: const TextStyle(
                          fontFamily: 'Rajdhani',
                          fontSize: 14,
                          color: kTextPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        e['detail'] as String,
                        style: TextStyle(
                          fontFamily: 'Rajdhani',
                          fontSize: 12,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(
                duration: 400.ms,
                delay: Duration(milliseconds: 200 + i * 80),
              );
        }),
      ],
    );
  }

  // ── Subscription Section ───────────────────────────────────────────────────
  Widget _buildSubscriptionSection(user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: 'YOUR PLAN'),
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: kBgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: user.isPremium
                  ? kGoldAccent.withOpacity(0.5)
                  : kCardBorder,
            ),
            boxShadow: user.isPremium
                ? [
                    BoxShadow(
                        color: kGoldAccent.withOpacity(0.1),
                        blurRadius: 12)
                  ]
                : [],
          ),
          child: Row(
            children: [
              Icon(
                user.isPremium
                    ? Icons.workspace_premium
                    : Icons.person_outline,
                color: user.isPremium ? kGoldAccent : kTextSecondary,
                size: 28,
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.isPremium ? 'PREMIUM AWAKENED' : 'FREE TIER',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 14,
                      color: user.isPremium ? kGoldAccent : kTextPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    user.isPremium
                        ? 'All paths unlocked'
                        : 'Upgrade to unlock wealth & more',
                    style: const TextStyle(
                      fontFamily: 'Rajdhani',
                      fontSize: 12,
                      color: kTextSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!user.isPremium) ...[
          const SizedBox(height: AppSpacing.md),
          const Text(
            'UPGRADE YOUR PATH',
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 11,
              color: kTextSecondary,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ..._buildPlanCards(context),
        ],
      ],
    );
  }

  List<Widget> _buildPlanCards(BuildContext context) {
    final plans = [
      {
        'name': 'Monthly',
        'price': '\$4.99',
        'period': 'per month',
        'badge': null,
        'colors': [kNeonBlue, kNeonViolet],
      },
      {
        'name': 'Yearly',
        'price': '\$39.99',
        'period': 'per year',
        'badge': 'SAVE 33%',
        'colors': [kNeonViolet, kNeonPurple],
      },
      {
        'name': 'Lifetime',
        'price': '\$89.99',
        'period': 'one-time',
        'badge': 'BEST VALUE',
        'colors': [kGoldAccent, kGoldAccent.withOpacity(0.6)],
      },
    ];

    return plans.asMap().entries.map((entry) {
      final i = entry.key;
      final plan = entry.value;
      final colors = plan['colors'] as List<Color>;
      final badge = plan['badge'] as String?;

      return Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        decoration: BoxDecoration(
          color: kBgCard,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: colors[0].withOpacity(0.4), width: 1.5),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: 4),
          leading: ShaderMask(
            shaderCallback: (rect) =>
                LinearGradient(colors: colors).createShader(rect),
            child: Icon(
              i == 2 ? Icons.all_inclusive : Icons.calendar_today,
              color: Colors.white,
              size: 24,
            ),
          ),
          title: Text(
            plan['name'] as String,
            style: const TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 13,
              color: kTextPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            plan['period'] as String,
            style: const TextStyle(
              fontFamily: 'Rajdhani',
              fontSize: 12,
              color: kTextSecondary,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (badge != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: colors[0].withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                    border:
                        Border.all(color: colors[0].withOpacity(0.5)),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 8,
                      color: colors[0],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              ShaderMask(
                shaderCallback: (rect) =>
                    LinearGradient(colors: colors).createShader(rect),
                child: Text(
                  plan['price'] as String,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('${plan['name']} plan selected'),
              backgroundColor: kBgCard,
            ));
          },
        ),
      ).animate().fadeIn(
            duration: 350.ms,
            delay: Duration(milliseconds: 100 + i * 80),
          );
    }).toList();
  }

  // ── Settings Section ───────────────────────────────────────────────────────
  Widget _buildSettingsSection(
    BuildContext context, {
    required bool notificationsOn,
    required int selectedTheme,
  }) {
    final themes = ['Dark System', 'Deep Void', 'Midnight Blue'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: 'SETTINGS'),
        const SizedBox(height: AppSpacing.sm),
        Container(
          decoration: BoxDecoration(
            color: kBgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kCardBorder),
          ),
          child: Column(
            children: [
              _buildSettingsTile(
                icon: Icons.notifications_outlined,
                title: 'Daily Quest Reminder',
                trailing: Switch(
                  value: notificationsOn,
                  onChanged: (v) => ref
                      .read(_notificationsEnabledProvider.notifier)
                      .state = v,
                  activeColor: kNeonBlue,
                  inactiveThumbColor: kTextSecondary,
                  inactiveTrackColor: kCardBorder,
                ),
                hasDivider: true,
              ),
              if (notificationsOn)
                _buildSettingsTile(
                  icon: Icons.access_time,
                  title: 'Reminder Time',
                  trailing: GestureDetector(
                    onTap: () => _pickReminderTime(context),
                    child: Consumer(builder: (_, ref, __) {
                      final h = ref.watch(_reminderHourProvider);
                      return Text(
                        '${h.toString().padLeft(2, '0')}:00',
                        style: const TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 13,
                          color: kNeonBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    }),
                  ),
                  hasDivider: true,
                ),
              _buildSettingsTile(
                icon: Icons.palette_outlined,
                title: 'Theme',
                trailing: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: selectedTheme,
                    dropdownColor: kBgCard,
                    style: const TextStyle(
                      fontFamily: 'Rajdhani',
                      fontSize: 13,
                      color: kTextPrimary,
                    ),
                    items: themes
                        .asMap()
                        .entries
                        .map((e) => DropdownMenuItem(
                            value: e.key, child: Text(e.value)))
                        .toList(),
                    onChanged: (v) => ref
                        .read(_selectedThemeProvider.notifier)
                        .state = v ?? 0,
                  ),
                ),
                hasDivider: true,
              ),
              _buildSettingsTile(
                icon: Icons.star_outline,
                title: 'Rate the App',
                trailing: const Icon(Icons.chevron_right,
                    color: kTextSecondary),
                hasDivider: true,
                onTap: () {},
              ),
              _buildSettingsTile(
                icon: Icons.info_outline,
                title: 'About',
                trailing: const Text(
                  'v1.0.0',
                  style: TextStyle(
                    fontFamily: 'Rajdhani',
                    fontSize: 13,
                    color: kTextSecondary,
                  ),
                ),
                hasDivider: false,
              ),
            ],
          ),
        ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
      ],
    );
  }

  // ── Reset Button ───────────────────────────────────────────────────────────
  Widget _buildResetButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _showResetDialog(context),
        icon: const Icon(Icons.restart_alt, color: kDangerRed, size: 18),
        label: const Text(
          'RESET PROGRESS',
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 12,
            color: kDangerRed,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: kDangerRed.withOpacity(0.5)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required Widget trailing,
    bool hasDivider = true,
    Color? titleColor,
    VoidCallback? onTap,
  }) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Icon(icon, color: titleColor ?? kTextSecondary, size: 20),
          title: Text(
            title,
            style: TextStyle(
              fontFamily: 'Rajdhani',
              fontSize: 15,
              color: titleColor ?? kTextPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          trailing: trailing,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: 2),
        ),
        if (hasDivider)
          Divider(
            height: 1,
            color: kCardBorder.withOpacity(0.6),
            indent: 56,
            endIndent: AppSpacing.md,
          ),
      ],
    );
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final current = ref.read(_reminderHourProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current, minute: 0),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: kNeonBlue,
            onPrimary: Colors.white,
            surface: kBgCard,
            onSurface: kTextPrimary,
          ),
          dialogBackgroundColor: kBgCard,
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      ref.read(_reminderHourProvider.notifier).state = picked.hour;
    }
  }

  Future<void> _showResetDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kBgCard,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'RESET PROGRESS',
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 15,
            color: kDangerRed,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'This will permanently erase all your XP, levels, quests, and streaks. This cannot be undone.',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontSize: 14,
            color: kTextSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL',
                style: TextStyle(
                    color: kTextSecondary,
                    fontFamily: 'Orbitron',
                    fontSize: 11)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('RESET EVERYTHING',
                style: TextStyle(
                    color: kDangerRed,
                    fontFamily: 'Orbitron',
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref.read(userProvider.notifier).resetProgress();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_complete', false);
      if (!mounted) return;
      ref.read(onboardingStatusProvider.notifier).state = false;
      // ignore: use_build_context_synchronously
      context.go('/onboarding');
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section Header
// ─────────────────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Orbitron',
        fontSize: 12,
        color: kNeonBlue,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }
}
