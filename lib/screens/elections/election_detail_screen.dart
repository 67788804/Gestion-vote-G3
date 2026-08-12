import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';
import 'vote_screen.dart';

class ElectionDetailScreen extends StatelessWidget {
  final String electionId;
  const ElectionDetailScreen({super.key, required this.electionId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final election = provider.getElection(electionId);

    if (election == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Élection')),
        body: const EmptyState(
          icon: Icons.error_outline,
          title: 'Élection introuvable',
          subtitle: 'Cette élection n\'existe pas ou a été supprimée.',
        ),
      );
    }

    final aVote = provider.aDejaVote(election.id);
    final dateFormat = DateFormat('dd MMMM yyyy à HH:mm', 'fr');
    final canVote = election.status == ElectionStatus.enCours &&
        !aVote &&
        (provider.currentUser?.estEligible ?? false);

    return Scaffold(
      backgroundColor: AppColors.fond,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.rouge,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: election.status == ElectionStatus.enCours
                      ? AppColors.gradientVert
                      : AppColors.gradientRouge,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Text(election.type.icon,
                                style: const TextStyle(fontSize: 32)),
                            const SizedBox(width: 10),
                            StatusBadge(status: election.status),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          election.titre,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          election.type.label,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 14,
                          ),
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
                  // Info cards
                  Row(
                    children: [
                      Expanded(
                        child: _InfoBox(
                          icon: Icons.calendar_today,
                          label: 'Début',
                          value: dateFormat.format(election.dateDebut),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _InfoBox(
                          icon: Icons.event,
                          label: 'Fin',
                          value: dateFormat.format(election.dateFin),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoBox(
                          icon: Icons.people,
                          label: 'Inscrits',
                          value: NumberFormat('#,###', 'fr')
                              .format(election.totalElecteursInscrits),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _InfoBox(
                          icon: Icons.how_to_vote,
                          label: 'Votes',
                          value: NumberFormat('#,###', 'fr')
                              .format(election.totalVotes),
                        ),
                      ),
                    ],
                  ),

                  // Participation
                  if (election.status == ElectionStatus.enCours ||
                      election.status == ElectionStatus.terminee) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Taux de participation',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              Text(
                                '${election.tauxParticipation.toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                  color: AppColors.vert,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LinearPercentIndicator(
                            lineHeight: 12,
                            percent: (election.tauxParticipation / 100)
                                .clamp(0.0, 1.0),
                            backgroundColor: Colors.grey.shade100,
                            progressColor: AppColors.vert,
                            barRadius: const Radius.circular(6),
                            padding: EdgeInsets.zero,
                            animation: true,
                            animationDuration: 1000,
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Description
                  if (election.description.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const SectionHeader(title: 'Description'),
                    const SizedBox(height: 8),
                    Text(
                      election.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.grisTexte,
                        height: 1.5,
                      ),
                    ),
                  ],

                  // Localisation
                  if (election.province != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 18, color: AppColors.rouge),
                        const SizedBox(width: 6),
                        Text(
                          [
                            if (election.commune != null) election.commune,
                            election.province,
                          ].join(', '),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],

                  // Candidats
                  const SizedBox(height: 24),
                  SectionHeader(
                    title: 'Candidats (${election.candidats.length})',
                  ),
                  const SizedBox(height: 8),
                  ...election.candidats.map((c) => CandidatCard(
                        candidat: c,
                        showVotes: election.resultatsPublics &&
                            (election.status == ElectionStatus.enCours ||
                                election.status == ElectionStatus.terminee),
                        totalVotes: election.totalVotes,
                        onTap: () => _showCandidatDetail(context, c),
                      )),

                  // Badge déjà voté
                  if (aVote) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.vertClair,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppColors.vert.withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle,
                              color: AppColors.vert, size: 28),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Vous avez déjà voté',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.vert,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  'Merci d\'avoir exercé votre droit civique !',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.vertFonce,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn().shake(hz: 0.5, duration: 400.ms),
                  ],

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: canVote
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                child: NationalButton(
                  label: 'Voter maintenant',
                  icon: Icons.how_to_vote,
                  isGreen: true,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => VoteScreen(electionId: election.id),
                      ),
                    );
                  },
                ),
              ),
            )
          : null,
    );
  }

  void _showCandidatDetail(BuildContext context, Candidat c) {
    Color partiColor = AppColors.grisFonce;
    if (c.couleurParti != null) {
      try {
        partiColor =
            Color(int.parse(c.couleurParti!.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 40,
              backgroundColor: partiColor.withValues(alpha: 0.15),
              child: Text(
                c.initiales,
                style: TextStyle(
                  color: partiColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              c.nomComplet.trim().isEmpty ? c.nom : c.nomComplet,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (c.parti != null) ...[
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: partiColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  c.parti!,
                  style: TextStyle(
                    color: partiColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
            if (c.slogan != null) ...[
              const SizedBox(height: 10),
              Text(
                '"${c.slogan}"',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (c.biographie.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                c.biographie,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.grisTexte,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 12),
            Text(
              'Bulletin n° ${c.numeroBulletin}',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.grisFonce,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoBox({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.rouge),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.grisFonce),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.noir,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
