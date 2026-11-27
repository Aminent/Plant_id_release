import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../main.dart';
import '../theme/app_theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: const Text('Paramètres'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          // ── Compte ──────────────────────────────────────────────
          _SectionHeader(label: 'Compte'),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: cs.primaryContainer,
              child: Icon(Icons.person, color: cs.primary),
            ),
            title: Text(user?.displayName ?? 'Utilisateur',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(user?.email ?? '—',
                style: AppTextStyles.caption
                    .copyWith(color: cs.onSurface.withOpacity(0.5))),
          ),
          const Divider(indent: 16, endIndent: 16),

          // ── Apparence ───────────────────────────────────────────
          _SectionHeader(label: 'Apparence'),
          SwitchListTile(
            secondary: Icon(
              isDark ? Icons.nightlight_round : Icons.wb_sunny,
              color: cs.primary,
            ),
            title: const Text('Mode sombre'),
            value: isDark,
            activeColor: cs.primary,
            onChanged: (val) {
              themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
            },
          ),
          const Divider(indent: 16, endIndent: 16),

          // ── À propos ────────────────────────────────────────────
          _SectionHeader(label: 'À propos'),
          ListTile(
            leading: Icon(Icons.info_outline, color: cs.primary),
            title: const Text('Version'),
            trailing: Text('1.0.0',
                style:
                    AppTextStyles.bodySmall.copyWith(color: cs.onSurface.withOpacity(0.45))),
          ),
          ListTile(
            leading: Icon(Icons.local_florist, color: cs.primary),
            title: const Text('Identification via Plant.id API'),
            subtitle: Text('Powered by kindwise.com',
                style: AppTextStyles.caption
                    .copyWith(color: cs.onSurface.withOpacity(0.5))),
          ),
          const Divider(indent: 16, endIndent: 16),

          // ── Déconnexion ─────────────────────────────────────────
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Se déconnecter'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.disease,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
              ),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Déconnexion'),
                    content:
                        const Text('Voulez-vous vraiment vous déconnecter ?'),
                    actions: [
                      TextButton(
                          child: const Text('Annuler'),
                          onPressed: () => Navigator.pop(context, false)),
                      TextButton(
                        child: Text('Déconnexion',
                            style: TextStyle(color: AppColors.disease)),
                        onPressed: () => Navigator.pop(context, true),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await FirebaseAuth.instance.signOut();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
