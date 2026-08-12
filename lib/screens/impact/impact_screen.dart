import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';

/// Dashboard d'impact pour investisseurs, bailleurs et partenaires
class ImpactScreen extends StatefulWidget {
  const ImpactScreen({super.key});

  @override
  State<ImpactScreen> createState() => _ImpactScreenState();
}

class _ImpactScreenState extends State<ImpactScreen> {
  String _filter = 'tous';

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final metrics = _filter == 'tous'
        ? p.impactMetrics
        : p.impactMetrics.where((m) => m.categorie == _filter).toList();

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Impact & Investissement'),
        backgroundColor: const Color(0xFF1A1A2E),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Pitch investisseur
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1A1A2E),
                  Color(0xFF0F3460),
                  Color(0xFF0D5C1F),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Vote Burundi — Thesis d\'investissement',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Plateforme nationale de démocratie numérique. '
                  'Réduit le coût du vote de 93%, couvre 18 provinces, '
                  'intègre diaspora + biométrie + blockchain. '
                  'Prête pour passage à l\'échelle régionale (EAC).',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PitchChip('ROI 4.2x'),
                    _PitchChip('\$0.12 / vote'),
                    _PitchChip('4.85M électeurs'),
                    _PitchChip('Open & auditable'),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn().slideY(begin: 0.1),

          const SizedBox(height: 24),

          // Filtres
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FChip('Tous', 'tous', _filter, (v) => setState(() => _filter = v)),
                _FChip('Gouvernance', 'gouvernance', _filter, (v) => setState(() => _filter = v)),
                _FChip('Tech', 'tech', _filter, (v) => setState(() => _filter = v)),
                _FChip('Social', 'social', _filter, (v) => setState(() => _filter = v)),
                _FChip('Économique', 'economique', _filter, (v) => setState(() => _filter = v)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // KPIs grid
          const SectionHeader(title: 'Indicateurs clés (KPIs)'),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.15,
            ),
            itemCount: metrics.length,
            itemBuilder: (_, i) => _MetricCard(metric: metrics[i])
                .animate()
                .fadeIn(delay: (50 * i).ms),
          ),

          const SizedBox(height: 28),
          const SectionHeader(title: 'Pourquoi investir ?'),
          const SizedBox(height: 10),
          ..._reasons.map((r) => _ReasonTile(
                icon: r.$1,
                title: r.$2,
                desc: r.$3,
                color: r.$4,
              )),

          const SizedBox(height: 28),
          const SectionHeader(title: 'Partenaires & bailleurs'),
          const SizedBox(height: 10),
          ...p.partenaires.map((part) => _PartnerTile(p: part)),

          const SizedBox(height: 28),
          // CTA
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.gradientNational,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text(
                  'Devenir partenaire',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Bailleurs, tech partners, diaspora investors — '
                  'contactez la CENI pour un dossier d\'investissement complet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'invest@ceni.bi · +257 22 00 00 00\nGitega, République du Burundi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  static const _reasons = <(IconData, String, String, Color)>[
    (
      Icons.trending_down,
      'Coût divisé par 15',
      'De 1,80\$ par vote papier à 0,12\$ en digital. Économies massives pour l\'État.',
      AppColors.vert,
    ),
    (
      Icons.public,
      'Marché régional EAC',
      'Modèle réplicable au Rwanda, RDC, Tanzanie, Kenya, Ouganda — 300M+ citoyens.',
      Colors.blue,
    ),
    (
      Icons.security,
      'Confiance & conformité',
      'Blockchain + biométrie + audit trail. Standards internationaux d\'observation.',
      AppColors.rouge,
    ),
    (
      Icons.groups,
      'Inclusion diaspora',
      '500K+ Burundais à l\'étranger. Premier canal de vote extraterritorial digital.',
      Colors.orange,
    ),
    (
      Icons.school,
      'Éducation civique',
      'Module d\'apprentissage intégré. Impact social mesurable auprès des jeunes.',
      Colors.purple,
    ),
    (
      Icons.analytics,
      'Data & analytics',
      'Données de participation en temps réel pour décideurs, ONGs et chercheurs.',
      Colors.teal,
    ),
  ];
}

class _MetricCard extends StatelessWidget {
  final ImpactMetric metric;
  const _MetricCard({required this.metric});

  Color get _catColor {
    switch (metric.categorie) {
      case 'tech':
        return Colors.blue;
      case 'social':
        return Colors.purple;
      case 'economique':
        return Colors.orange;
      default:
        return AppColors.vert;
    }
  }

  @override
  Widget build(BuildContext context) {
    final positive = (metric.evolution ?? 0) >= 0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(metric.icon, style: const TextStyle(fontSize: 20)),
              const Spacer(),
              if (metric.evolution != null && metric.evolution != 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: (positive ? AppColors.vert : AppColors.rouge)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${positive ? '+' : ''}${metric.evolution!.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: positive ? AppColors.vert : AppColors.rouge,
                    ),
                  ),
                ),
            ],
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                metric.valeur,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: _catColor,
                ),
              ),
              if (metric.unite.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 2, bottom: 4),
                  child: Text(
                    metric.unite,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _catColor.withValues(alpha: 0.7),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            metric.titre,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.grisTexte,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ReasonTile extends StatelessWidget {
  final IconData icon;
  final String title, desc;
  final Color color;

  const _ReasonTile({
    required this.icon,
    required this.title,
    required this.desc,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 3),
                Text(desc,
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grisFonce,
                        height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PartnerTile extends StatelessWidget {
  final Partenaire p;
  const _PartnerTile({required this.p});

  Color get _typeColor {
    switch (p.type) {
      case 'bailleur':
        return AppColors.vert;
      case 'tech':
        return Colors.blue;
      case 'ong':
        return Colors.orange;
      case 'diaspora':
        return Colors.purple;
      default:
        return AppColors.rouge;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: _typeColor.withValues(alpha: 0.12),
            child: Text(
              p.nom.isNotEmpty ? p.nom[0] : '?',
              style: TextStyle(
                  color: _typeColor, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.nom,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                Text(
                  '${p.type.toUpperCase()} · ${p.pays}',
                  style: TextStyle(
                      fontSize: 11, color: _typeColor, fontWeight: FontWeight.w600),
                ),
                if (p.description.isNotEmpty)
                  Text(p.description,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.grisFonce),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PitchChip extends StatelessWidget {
  final String label;
  const _PitchChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700)),
    );
  }
}

class _FChip extends StatelessWidget {
  final String label, value, current;
  final ValueChanged<String> onTap;
  const _FChip(this.label, this.value, this.current, this.onTap);

  @override
  Widget build(BuildContext context) {
    final sel = current == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => onTap(value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: sel ? AppColors.rouge : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: sel ? AppColors.rouge : Colors.grey.shade300),
          ),
          child: Text(label,
              style: TextStyle(
                color: sel ? Colors.white : AppColors.grisTexte,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              )),
        ),
      ),
    );
  }
}
