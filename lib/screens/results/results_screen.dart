import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';
import '../elections/election_detail_screen.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  String? _selectedElectionId;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final electionsAvecResultats = provider.elections
        .where((e) =>
            e.resultatsPublics &&
            (e.status == ElectionStatus.enCours ||
                e.status == ElectionStatus.terminee))
        .toList();

    if (electionsAvecResultats.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Résultats')),
        body: const EmptyState(
          icon: Icons.bar_chart,
          title: 'Aucun résultat disponible',
          subtitle:
              'Les résultats seront publiés une fois les élections terminées.',
        ),
      );
    }

    // Auto-select first
    _selectedElectionId ??= electionsAvecResultats.first.id;
    final election = provider.getElection(_selectedElectionId!) ??
        electionsAvecResultats.first;

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Résultats'),
        actions: [
          if (election.status == ElectionStatus.enCours)
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 8, color: Colors.greenAccent),
                  SizedBox(width: 4),
                  Text(
                    'EN DIRECT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sélecteur d'élection
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: election.id,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  items: electionsAvecResultats
                      .map((e) => DropdownMenuItem(
                            value: e.id,
                            child: Text(
                              '${e.type.icon} ${e.titre}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedElectionId = v),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Stats globales
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Total votes',
                    value: _fmt(election.totalVotes),
                    icon: Icons.how_to_vote,
                    color: AppColors.rouge,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    title: 'Participation',
                    value:
                        '${election.tauxParticipation.toStringAsFixed(1)}%',
                    icon: Icons.people,
                    color: AppColors.vert,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Inscrits',
                    value: _fmt(election.totalElecteursInscrits),
                    icon: Icons.badge,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    title: 'Candidats',
                    value: '${election.candidats.length}',
                    icon: Icons.groups,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),

            // Vainqueur (si terminée)
            if (election.status == ElectionStatus.terminee &&
                election.vainqueur != null) ...[
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientVert,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.vert.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(Icons.emoji_events, color: Colors.white, size: 36),
                    const SizedBox(height: 8),
                    const Text(
                      'VAINQUEUR',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      election.vainqueur!.nomComplet.trim().isEmpty
                          ? election.vainqueur!.nom
                          : election.vainqueur!.nomComplet,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (election.vainqueur!.parti != null)
                      Text(
                        election.vainqueur!.parti!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      '${_fmt(election.vainqueur!.votes)} votes (${election.totalVotes > 0 ? (election.vainqueur!.votes / election.totalVotes * 100).toStringAsFixed(1) : 0}%)',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn().scale(
                  begin: const Offset(0.95, 0.95),
                  duration: 500.ms),
            ],

            // Graphique camembert
            const SizedBox(height: 24),
            const SectionHeader(title: 'Répartition des votes'),
            const SizedBox(height: 12),
            Container(
              height: 260,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: election.totalVotes == 0
                  ? const Center(child: Text('Aucun vote pour le moment'))
                  : Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 3,
                              centerSpaceRadius: 40,
                              sections: _buildPieSections(election),
                              pieTouchData: PieTouchData(enabled: true),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: election.candidats.map((c) {
                              final color = _candidatColor(c);
                              final pct = election.totalVotes > 0
                                  ? c.votes / election.totalVotes * 100
                                  : 0.0;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: color,
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        c.nomComplet.trim().isEmpty
                                            ? c.nom
                                            : c.prenom.isNotEmpty
                                                ? c.prenom
                                                : c.nom,
                                        style: const TextStyle(fontSize: 11),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '${pct.toStringAsFixed(0)}%',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: color,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
            ).animate().fadeIn(delay: 200.ms),

            // Classement détaillé
            const SizedBox(height: 24),
            const SectionHeader(title: 'Classement détaillé'),
            const SizedBox(height: 8),
            ..._sortedCandidats(election).asMap().entries.map((entry) {
              final rank = entry.key + 1;
              final c = entry.value;
              final pct = election.totalVotes > 0
                  ? c.votes / election.totalVotes
                  : 0.0;
              final color = _candidatColor(c);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: rank == 1
                      ? Border.all(color: AppColors.or, width: 2)
                      : null,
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
                      children: [
                        // Rang
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: rank == 1
                                ? AppColors.or
                                : rank == 2
                                    ? Colors.grey.shade400
                                    : rank == 3
                                        ? const Color(0xFFCD7F32)
                                        : Colors.grey.shade200,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '$rank',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: rank <= 3 ? 16 : 14,
                                color: rank > 3
                                    ? AppColors.grisFonce
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: color.withValues(alpha: 0.15),
                          child: Text(
                            c.initiales,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.nomComplet.trim().isEmpty
                                    ? c.nom
                                    : c.nomComplet,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              if (c.parti != null)
                                Text(
                                  c.parti!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: color,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${(pct * 100).toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: color,
                              ),
                            ),
                            Text(
                              '${_fmt(c.votes)} votes',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.grisFonce,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearPercentIndicator(
                      lineHeight: 8,
                      percent: pct.clamp(0.0, 1.0),
                      backgroundColor: Colors.grey.shade100,
                      progressColor: color,
                      barRadius: const Radius.circular(4),
                      padding: EdgeInsets.zero,
                      animation: true,
                      animationDuration: 800,
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(delay: (100 * rank).ms)
                  .slideX(begin: 0.05);
            }),

            // Lien détail
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ElectionDetailScreen(electionId: election.id),
                    ),
                  );
                },
                icon: const Icon(Icons.info_outline, size: 18),
                label: const Text('Détails de l\'élection'),
                style: TextButton.styleFrom(foregroundColor: AppColors.rouge),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  List<Candidat> _sortedCandidats(Election e) {
    final list = List<Candidat>.from(e.candidats);
    list.sort((a, b) => b.votes.compareTo(a.votes));
    return list;
  }

  Color _candidatColor(Candidat c) {
    if (c.couleurParti != null) {
      try {
        return Color(int.parse(c.couleurParti!.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }
    return AppColors.grisFonce;
  }

  List<PieChartSectionData> _buildPieSections(Election election) {
    return election.candidats.map((c) {
      final pct =
          election.totalVotes > 0 ? c.votes / election.totalVotes * 100 : 0.0;
      final color = _candidatColor(c);
      return PieChartSectionData(
        value: c.votes.toDouble(),
        title: pct >= 8 ? '${pct.toStringAsFixed(0)}%' : '',
        color: color,
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  String _fmt(int n) {
    return NumberFormat.compact(locale: 'fr').format(n);
  }
}
