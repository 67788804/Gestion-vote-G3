import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';
import 'election_detail_screen.dart';

class ElectionsScreen extends StatefulWidget {
  const ElectionsScreen({super.key});

  @override
  State<ElectionsScreen> createState() => _ElectionsScreenState();
}

class _ElectionsScreenState extends State<ElectionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _search = '';
  ElectionType? _filterType;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Election> _filter(List<Election> list) {
    var result = list;
    if (_search.isNotEmpty) {
      result = result
          .where((e) =>
              e.titre.toLowerCase().contains(_search.toLowerCase()) ||
              e.description.toLowerCase().contains(_search.toLowerCase()))
          .toList();
    }
    if (_filterType != null) {
      result = result.where((e) => e.type == _filterType).toList();
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Élections'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // Recherche
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Rechercher une élection...',
                    hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                    prefixIcon:
                        Icon(Icons.search, color: Colors.white.withValues(alpha: 0.7)),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.15),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white54),
                    ),
                  ),
                ),
              ),
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                indicatorWeight: 3,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                labelStyle: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13),
                tabs: [
                  Tab(
                    text:
                        'En cours (${provider.electionsActives.length})',
                  ),
                  Tab(
                    text:
                        'À venir (${provider.electionsProgrammees.length})',
                  ),
                  Tab(
                    text:
                        'Terminées (${provider.electionsTerminees.length})',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // Filtres type
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _FilterChip(
                  label: 'Tous',
                  selected: _filterType == null,
                  onTap: () => setState(() => _filterType = null),
                ),
                ...ElectionType.values.map((t) => _FilterChip(
                      label: '${t.icon} ${t.label}',
                      selected: _filterType == t,
                      onTap: () => setState(() => _filterType = t),
                    )),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _ElectionList(
                  elections: _filter(provider.electionsActives),
                  provider: provider,
                ),
                _ElectionList(
                  elections: _filter(provider.electionsProgrammees),
                  provider: provider,
                ),
                _ElectionList(
                  elections: _filter(provider.electionsTerminees),
                  provider: provider,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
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

class _ElectionList extends StatelessWidget {
  final List<Election> elections;
  final AppProvider provider;

  const _ElectionList({required this.elections, required this.provider});

  @override
  Widget build(BuildContext context) {
    if (elections.isEmpty) {
      return const EmptyState(
        icon: Icons.ballot_outlined,
        title: 'Aucune élection',
        subtitle: 'Il n\'y a pas d\'élection dans cette catégorie pour le moment.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: elections.length,
      itemBuilder: (_, i) {
        final e = elections[i];
        return ElectionCard(
          election: e,
          aVote: provider.aDejaVote(e.id),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ElectionDetailScreen(electionId: e.id),
              ),
            );
          },
        );
      },
    );
  }
}
