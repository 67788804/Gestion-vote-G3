import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../elections/election_detail_screen.dart';
import '../notifications/notifications_screen.dart';
import '../bureaux/bureaux_screen.dart';
import '../card/voter_card_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser!;
    final actives = provider.electionsActives;
    final programmees = provider.electionsProgrammees;

    return Scaffold(
      backgroundColor: AppColors.fond,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.rouge,
            actions: [
              IconButton(
                icon: Badge(
                  isLabelVisible: provider.notificationsNonLues > 0,
                  label: Text('${provider.notificationsNonLues}'),
                  child: const Icon(Icons.notifications_outlined,
                      color: Colors.white),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const NotificationsScreen()),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.rouge, AppColors.rougeFonce, Color(0xFF0D5C1F)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const BurundiFlagWidget(size: 40),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Vote Burundi',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          _greeting(),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          user.prenom,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.location_on,
                                size: 14,
                                color: Colors.white.withValues(alpha: 0.7)),
                            const SizedBox(width: 4),
                            Text(
                              '${user.commune}, ${user.province}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 12),
                            if (user.estVerifie)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.vert,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.verified,
                                        size: 12, color: Colors.white),
                                    SizedBox(width: 3),
                                    Text(
                                      'Vérifié',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Contenu
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats rapides
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Élections actives',
                          value: '${actives.length}',
                          icon: Icons.how_to_vote,
                          color: AppColors.vert,
                        ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'À venir',
                          value: '${programmees.length}',
                          icon: Icons.event,
                          color: AppColors.rouge,
                        ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Mes votes',
                          value: '${provider.electionsVotees.length}',
                          icon: Icons.check_circle,
                          color: AppColors.vert,
                        ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.1),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'Bureaux',
                          value: '${provider.bureaux.length}',
                          icon: Icons.location_on,
                          color: AppColors.rouge,
                        ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.1),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                                    // Actions rapides
                  const SectionHeader(title: 'Actions rapides'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _QuickAction(
                        icon: Icons.how_to_vote,
                        label: 'Voter',
                        color: AppColors.vert,
                        onTap: () {
                          if (actives.isNotEmpty) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ElectionDetailScreen(
                                    electionId: actives.first.id),
                              ),
                            );
                          }
                        },
                      ),
                      _QuickAction(
                        icon: Icons.badge,
                        label: 'Ma carte',
                        color: AppColors.noir,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const VoterCardScreen()),
                          );
                        },
                      ),
                      _QuickAction(
                        icon: Icons.location_on,
                        label: 'Bureaux',
                        color: AppColors.vert,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const BureauxScreen()),
                          );
                        },
                      ),
                      _QuickAction(
                        icon: Icons.help_outline,
                        label: 'Aide',
                        color: AppColors.rouge,
                        onTap: () => _showHelp(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Élections en cours
                  if (actives.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Élections en cours',
                      actionLabel: 'Voir tout',
                      onAction: () {},
                    ),
                    const SizedBox(height: 8),
                    ...actives.map((e) => ElectionCard(
                          election: e,
                          aVote: provider.aDejaVote(e.id),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ElectionDetailScreen(electionId: e.id),
                              ),
                            );
                          },
                        )),
                  ],

                  // Élections à venir
                  if (programmees.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const SectionHeader(title: 'Prochaines élections'),
                    const SizedBox(height: 8),
                    ...programmees.take(2).map((e) => ElectionCard(
                          election: e,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ElectionDetailScreen(electionId: e.id),
                              ),
                            );
                          },
                        )),
                  ],

                  // Info CENI
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientNational,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.info_outline,
                              color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'CENI Burundi',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Commission Électorale Nationale Indépendante. Votez en toute transparence et sécurité.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 600.ms),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Mwiriwe · Bonjour';
    if (h < 18) return 'Mwiriwe · Bon après-midi';
    return 'Mwiriwe · Bonsoir';
  }

  void _showHelp(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.85,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Comment voter ?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            _HelpStep(
              num: '1',
              title: 'Vérifiez votre inscription',
              desc: 'Assurez-vous que votre carte d\'électeur est vérifiée.',
            ),
            _HelpStep(
              num: '2',
              title: 'Choisissez une élection',
              desc: 'Consultez les élections en cours dans l\'onglet Élections.',
            ),
            _HelpStep(
              num: '3',
              title: 'Sélectionnez votre candidat',
              desc: 'Lisez les biographies et choisissez librement.',
            ),
            _HelpStep(
              num: '4',
              title: 'Confirmez votre vote',
              desc: 'Votre vote est secret, sécurisé et définitif.',
            ),
            _HelpStep(
              num: '5',
              title: 'Recevez votre reçu',
              desc: 'Un hash unique confirme l\'enregistrement de votre vote.',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.vertClair,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Besoin d\'aide ?',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: AppColors.vert),
                  ),
                  SizedBox(height: 4),
                  Text('CENI : +257 22 00 00 00',
                      style: TextStyle(fontSize: 13)),
                  Text('support@ceni.bi', style: TextStyle(fontSize: 13)),
                  Text('www.ceni.bi', style: TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.grisTexte,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpStep extends StatelessWidget {
  final String num, title, desc;
  const _HelpStep(
      {required this.num, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              gradient: AppColors.gradientNational,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                num,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 2),
                Text(desc,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.grisFonce)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
