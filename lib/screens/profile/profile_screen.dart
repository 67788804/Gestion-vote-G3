import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';
import '../auth/login_screen.dart';
import '../notifications/notifications_screen.dart';
import '../bureaux/bureaux_screen.dart';
import '../card/voter_card_screen.dart';
import '../transparency/transparency_screen.dart';
import '../impact/impact_screen.dart';
import '../diaspora/diaspora_screen.dart';
import '../civic/civic_screen.dart';
import '../incidents/incidents_screen.dart';
import '../../widgets/voter_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Non connecté')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.fond,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.rouge,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.rouge,
                      AppColors.rougeFonce,
                      Color(0xFF0D5C1F),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          child: Text(
                            user.initiales,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user.nomComplet,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _roleLabel(user.role),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Vraie carte d'électeur recto/verso
                  VoterCardWidget(user: user, showFlip: true),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const VoterCardScreen()),
                        );
                      },
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: const Text('Voir la fiche complète'),
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.rouge),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Infos
                  const SectionHeader(title: 'Informations personnelles'),
                  const SizedBox(height: 8),
                  _ProfileTile(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: user.email,
                  ),
                  _ProfileTile(
                    icon: Icons.phone_outlined,
                    label: 'Téléphone',
                    value: user.telephone,
                  ),
                  _ProfileTile(
                    icon: Icons.location_city,
                    label: 'Province',
                    value: user.province,
                  ),
                  _ProfileTile(
                    icon: Icons.home_work_outlined,
                    label: 'Commune',
                    value: user.commune,
                  ),
                  _ProfileTile(
                    icon: Icons.calendar_today,
                    label: 'Âge',
                    value: '${user.age} ans',
                  ),
                  _ProfileTile(
                    icon: Icons.how_to_vote,
                    label: 'Votes effectués',
                    value: '${provider.electionsVotees.length}',
                  ),

                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Menu'),
                  const SizedBox(height: 8),

                  _MenuTile(
                    icon: Icons.badge_outlined,
                    title: 'Ma carte d\'électeur',
                    subtitle: 'Recto/verso · QR · biométrie',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const VoterCardScreen()),
                      );
                    },
                  ),
                  _MenuTile(
                    icon: Icons.link,
                    title: 'Transparence & Blockchain',
                    subtitle: 'Audit trail · vérifier un vote',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const TransparencyScreen()),
                      );
                    },
                  ),
                  _MenuTile(
                    icon: Icons.public,
                    title: 'Vote Diaspora',
                    subtitle: 'Ambassades & consulats',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const DiasporaScreen()),
                      );
                    },
                  ),
                  _MenuTile(
                    icon: Icons.school_outlined,
                    title: 'Éducation civique',
                    subtitle: 'Leçons & quiz',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const CivicScreen()),
                      );
                    },
                  ),
                  _MenuTile(
                    icon: Icons.report_outlined,
                    title: 'Signalements',
                    subtitle: 'Signaler une irrégularité',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const IncidentsScreen()),
                      );
                    },
                  ),
                  _MenuTile(
                    icon: Icons.trending_up,
                    title: 'Impact & Investissement',
                    subtitle: 'KPIs · partenaires · ROI',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const ImpactScreen()),
                      );
                    },
                  ),
                  _MenuTile(
                    icon: Icons.notifications_outlined,
                    title: 'Notifications',
                    badge: provider.notificationsNonLues > 0
                        ? '${provider.notificationsNonLues}'
                        : null,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const NotificationsScreen()),
                      );
                    },
                  ),
                  _MenuTile(
                    icon: Icons.location_on_outlined,
                    title: 'Bureaux de vote',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const BureauxScreen()),
                      );
                    },
                  ),
                  _MenuTile(
                    icon: Icons.history,
                    title: 'Historique de votes',
                    subtitle: '${provider.electionsVotees.length} élection(s)',
                    onTap: () => _showVoteHistory(context, provider),
                  ),
                  _MenuTile(
                    icon: Icons.info_outline,
                    title: 'À propos',
                    onTap: () => _showAbout(context),
                  ),
                  _MenuTile(
                    icon: Icons.help_outline,
                    title: 'Aide & Support',
                    onTap: () => _showSupport(context),
                  ),
                  _MenuTile(
                    icon: Icons.logout,
                    title: 'Déconnexion',
                    color: AppColors.rouge,
                    onTap: () => _logout(context, provider),
                  ),

                  const SizedBox(height: 24),
                  Text(
                    'Vote Burundi v1.0.0\nRépublique du Burundi 🇧🇮',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _roleLabel(UserRole role) {
    switch (role) {
      case UserRole.administrateur:
        return 'Administrateur CENI';
      case UserRole.observateur:
        return 'Observateur électoral';
      case UserRole.diaspora:
        return 'Électeur Diaspora';
      case UserRole.electeur:
        return 'Électeur';
    }
  }

  void _logout(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              await provider.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.rouge),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }

  void _showVoteHistory(BuildContext context, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        final votees = provider.elections
            .where((e) => provider.electionsVotees.contains(e.id))
            .toList();
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Historique de votes',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              if (votees.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Vous n\'avez pas encore voté.',
                      style: TextStyle(color: AppColors.grisFonce)),
                )
              else
                ...votees.map((e) => ListTile(
                      leading: Text(e.type.icon,
                          style: const TextStyle(fontSize: 24)),
                      title: Text(e.titre,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      subtitle: const Text('Vote enregistré ✓',
                          style: TextStyle(color: AppColors.vert, fontSize: 12)),
                      trailing: const Icon(Icons.check_circle,
                          color: AppColors.vert),
                    )),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Vote Burundi',
      applicationVersion: '1.0.0',
      applicationIcon: const BurundiFlagWidget(size: 48),
      applicationLegalese: '© 2026 CENI - République du Burundi',
      children: [
        const SizedBox(height: 12),
        const Text(
          'Application officielle de gestion de vote électronique pour la République du Burundi. '
          'Développée pour la Commission Électorale Nationale Indépendante (CENI).',
          style: TextStyle(fontSize: 13),
        ),
      ],
    );
  }

  void _showSupport(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Aide & Support',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            _SupportItem(
                icon: Icons.phone, title: 'Téléphone', value: '+257 22 00 00 00'),
            _SupportItem(
                icon: Icons.email, title: 'Email', value: 'support@ceni.bi'),
            _SupportItem(
                icon: Icons.language, title: 'Site web', value: 'www.ceni.bi'),
            _SupportItem(
                icon: Icons.location_on,
                title: 'Siège',
                value: 'Gitega, Burundi'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}


class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _ProfileTile(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.rouge),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(fontSize: 13, color: AppColors.grisFonce)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? badge;
  final Color? color;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.badge,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.noir;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: Colors.white,
        leading: Icon(icon, color: c),
        title: Text(title,
            style: TextStyle(fontWeight: FontWeight.w600, color: c, fontSize: 14)),
        subtitle: subtitle != null
            ? Text(subtitle!, style: const TextStyle(fontSize: 12))
            : null,
        trailing: badge != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.rouge,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(badge!,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              )
            : Icon(Icons.chevron_right, color: Colors.grey.shade400),
      ),
    );
  }
}

class _SupportItem extends StatelessWidget {
  final IconData icon;
  final String title, value;
  const _SupportItem(
      {required this.icon, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.rouge),
      title: Text(title, style: const TextStyle(fontSize: 12, color: AppColors.grisFonce)),
      subtitle: Text(value,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
    );
  }
}
