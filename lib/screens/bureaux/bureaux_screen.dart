import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';

class BureauxScreen extends StatefulWidget {
  const BureauxScreen({super.key});

  @override
  State<BureauxScreen> createState() => _BureauxScreenState();
}

class _BureauxScreenState extends State<BureauxScreen> {
  String? _filterProvince;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    var bureaux = provider.bureaux;

    if (_filterProvince != null) {
      bureaux =
          bureaux.where((b) => b.province == _filterProvince).toList();
    }
    if (_search.isNotEmpty) {
      bureaux = bureaux
          .where((b) =>
              b.nom.toLowerCase().contains(_search.toLowerCase()) ||
              b.commune.toLowerCase().contains(_search.toLowerCase()) ||
              b.colline.toLowerCase().contains(_search.toLowerCase()))
          .toList();
    }

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Bureaux de vote'),
      ),
      body: Column(
        children: [
          // Recherche
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Rechercher un bureau...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
              ),
            ),
          ),
          // Filtres province
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _Chip(
                  label: 'Tous',
                  selected: _filterProvince == null,
                  onTap: () => setState(() => _filterProvince = null),
                ),
                // Provinces présentes dans les bureaux
                ...provider.bureaux
                    .map((b) => b.province)
                    .toSet()
                    .map((p) => _Chip(
                          label: p,
                          selected: _filterProvince == p,
                          onTap: () =>
                              setState(() => _filterProvince = p),
                        )),
              ],
            ),
          ),
          // Liste
          Expanded(
            child: bureaux.isEmpty
                ? const EmptyState(
                    icon: Icons.location_off,
                    title: 'Aucun bureau trouvé',
                    subtitle:
                        'Essayez de modifier vos critères de recherche.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: bureaux.length,
                    itemBuilder: (_, i) => _BureauCard(bureau: bureaux[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.rouge : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.rouge : Colors.grey.shade300,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.grisTexte,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _BureauCard extends StatelessWidget {
  final BureauVote bureau;
  const _BureauCard({required this.bureau});

  @override
  Widget build(BuildContext context) {
    final occupation = bureau.capacite > 0
        ? bureau.electeursInscrits / bureau.capacite
        : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.rougeClair,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.account_balance,
                    color: AppColors.rouge, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bureau.nom,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    if (bureau.code.isNotEmpty)
                      Text(
                        bureau.code,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.rouge,
                          fontFamily: 'monospace',
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      '${bureau.colline} · ${bureau.commune}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grisFonce,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (bureau.adresse.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.place, size: 14, color: AppColors.grisFonce),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    bureau.adresse,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.grisFonce),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              _Badge(
                icon: Icons.map,
                label: bureau.province,
                color: AppColors.vert,
              ),
              const SizedBox(width: 8),
              _Badge(
                icon: Icons.people,
                label: '${bureau.electeursInscrits} inscrits',
                color: Colors.blue,
              ),
              const SizedBox(width: 8),
              _Badge(
                icon: Icons.meeting_room,
                label: 'Cap. ${bureau.capacite}',
                color: Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (bureau.aBiometrie)
                _Badge(icon: Icons.fingerprint, label: 'Biométrie', color: AppColors.vert),
              if (bureau.aBiometrie) const SizedBox(width: 8),
              _Badge(
                icon: bureau.aConnexion ? Icons.wifi : Icons.wifi_off,
                label: bureau.aConnexion ? 'En ligne' : 'Hors ligne',
                color: bureau.aConnexion ? Colors.blue : Colors.grey,
              ),
              if (bureau.votesEnregistres > 0) ...[
                const SizedBox(width: 8),
                _Badge(
                  icon: Icons.how_to_vote,
                  label: '${bureau.votesEnregistres} votes',
                  color: AppColors.rouge,
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: occupation.clamp(0.0, 1.0),
                    backgroundColor: Colors.grey.shade100,
                    valueColor: AlwaysStoppedAnimation(
                      occupation > 0.9
                          ? AppColors.rouge
                          : occupation > 0.7
                              ? Colors.orange
                              : AppColors.vert,
                    ),
                    minHeight: 6,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${(occupation * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Badge(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(label,
              style: TextStyle(
                  fontSize: 11, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
