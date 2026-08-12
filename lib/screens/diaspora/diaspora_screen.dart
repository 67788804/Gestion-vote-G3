import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';

class DiasporaScreen extends StatelessWidget {
  const DiasporaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final points = p.pointsDiaspora;
    final totalInscrits =
        points.fold<int>(0, (s, x) => s + x.electeursInscrits);
    final totalVotes =
        points.fold<int>(0, (s, x) => s + x.votesEnregistres);
    final user = p.currentUser;

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Vote Diaspora'),
        backgroundColor: const Color(0xFF0F3460),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F3460), Color(0xFF1A1A2E), Color(0xFF0D5C1F)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.public, color: Colors.white, size: 36),
                const SizedBox(height: 8),
                const Text(
                  'Burundais de l\'étranger',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Exercez votre droit de vote depuis votre pays de résidence '
                  'via les ambassades, consulats ou en ligne sécurisé.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatMini(
                      value: NumberFormat.compact(locale: 'fr')
                          .format(totalInscrits),
                      label: 'Inscrits',
                    ),
                    const SizedBox(width: 16),
                    _StatMini(
                      value:
                          NumberFormat.compact(locale: 'fr').format(totalVotes),
                      label: 'Votes',
                    ),
                    const SizedBox(width: 16),
                    _StatMini(
                      value: '${points.length}',
                      label: 'Points',
                    ),
                    const SizedBox(width: 16),
                    _StatMini(
                      value: totalInscrits > 0
                          ? '${(totalVotes / totalInscrits * 100).toStringAsFixed(0)}%'
                          : '0%',
                      label: 'Taux',
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (user?.estDiaspora == true) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.vertClair,
                borderRadius: BorderRadius.circular(14),
                border:
                    Border.all(color: AppColors.vert.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.flight, color: AppColors.vert),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Vous êtes enregistré comme diaspora',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.vert,
                          ),
                        ),
                        Text(
                          '${user!.villeResidence}, ${user.paysResidence} · Bureau: ${user.bureauVoteAssigne ?? "—"}',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.vertFonce),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          const SectionHeader(title: 'Comment voter depuis l\'étranger'),
          const SizedBox(height: 10),
          const _Step(
              n: '1',
              t: 'Inscrivez-vous',
              d: 'Créez un compte avec votre NCE et précisez votre pays de résidence.'),
          const _Step(
              n: '2',
              t: 'Vérification consulaire',
              d: 'Validez votre identité à l\'ambassade ou via visioconférence sécurisée.'),
          const _Step(
              n: '3',
              t: 'Votez en ligne ou sur place',
              d: 'Utilisez l\'app ou rendez-vous au point de vote diaspora le jour J.'),
          const _Step(
              n: '4',
              t: 'Reçu international',
              d: 'Recevez un hash ancré blockchain, vérifiable depuis n\'importe où.'),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Points de vote dans le monde'),
          const SizedBox(height: 10),
          ...points.map((pt) => _PointCard(point: pt)),
          const SizedBox(height: 20),
          if (user != null && !user.estDiaspora)
            NationalButton(
              label: 'S\'enregistrer comme diaspora',
              icon: Icons.public,
              onPressed: () {
                p.setDiasporaStatus(
                  pays: 'Belgique',
                  ville: 'Bruxelles',
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Statut diaspora activé'),
                    backgroundColor: AppColors.vert,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _StatMini extends StatelessWidget {
  final String value, label;
  const _StatMini({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900)),
        Text(label,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6), fontSize: 11)),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  final String n, t, d;
  const _Step({required this.n, required this.t, required this.d});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              gradient: AppColors.gradientNational,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(n,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                Text(d,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.grisFonce)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PointCard extends StatelessWidget {
  final PointDiaspora point;
  const _PointCard({required this.point});

  String get _typeLabel {
    switch (point.type) {
      case 'consulat':
        return 'Consulat';
      case 'centre_vote':
        return 'Centre de vote';
      default:
        return 'Ambassade';
    }
  }

  @override
  Widget build(BuildContext context) {
    final taux = point.electeursInscrits > 0
        ? point.votesEnregistres / point.electeursInscrits
        : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F3460).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.account_balance,
                    color: Color(0xFF0F3460), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(point.nom,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    Text(
                      '${point.ville}, ${point.pays}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.grisFonce),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: point.estOuvert
                      ? AppColors.vertClair
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  point.estOuvert ? 'Ouvert' : 'Fermé',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: point.estOuvert
                        ? AppColors.vert
                        : AppColors.grisFonce,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _Badge(label: _typeLabel, color: AppColors.vert),
              const SizedBox(width: 8),
              _Badge(
                label:
                    '${NumberFormat.compact(locale: 'fr').format(point.electeursInscrits)} inscrits',
                color: AppColors.vert,
              ),
              const SizedBox(width: 8),
              _Badge(
                label:
                    '${NumberFormat.compact(locale: 'fr').format(point.votesEnregistres)} votes',
                color: AppColors.rouge,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: taux.clamp(0.0, 1.0),
                    backgroundColor: Colors.grey.shade100,
                    valueColor:
                        const AlwaysStoppedAnimation(Color(0xFF0F3460)),
                    minHeight: 5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(taux * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10, color: color, fontWeight: FontWeight.w600)),
    );
  }
}
