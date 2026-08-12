import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';
import '../../data/provinces.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Administration CENI'),
        backgroundColor: AppColors.noir,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.or,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard, size: 20), text: 'Tableau'),
            Tab(icon: Icon(Icons.ballot, size: 20), text: 'Élections'),
            Tab(icon: Icon(Icons.people, size: 20), text: 'Électeurs'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _DashboardTab(provider: provider),
          _ElectionsTab(provider: provider),
          _ElecteursTab(provider: provider),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateElection(context, provider),
        backgroundColor: AppColors.vert,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nouvelle élection',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _showCreateElection(BuildContext context, AppProvider provider) {
    final titreCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    ElectionType type = ElectionType.communale;
    DateTime dateDebut = DateTime.now().add(const Duration(days: 7));
    DateTime dateFin = DateTime.now().add(const Duration(days: 8));
    String? province;
    int inscrits = 100000;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 16),
                const Text(
                  'Créer une élection',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: titreCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Titre *',
                    prefixIcon: Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    prefixIcon: Icon(Icons.description),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ElectionType>(
                  value: type,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: ElectionType.values
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text('${t.icon} ${t.label}'),
                          ))
                      .toList(),
                  onChanged: (v) => setModal(() => type = v!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: province,
                  decoration: const InputDecoration(
                    labelText: 'Province (optionnel = nationale)',
                    prefixIcon: Icon(Icons.map),
                  ),
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('Nationale')),
                    ...BurundiData.provinces.map(
                        (p) => DropdownMenuItem(value: p, child: Text(p))),
                  ],
                  onChanged: (v) => setModal(() => province = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Électeurs inscrits',
                    prefixIcon: Icon(Icons.people),
                  ),
                  onChanged: (v) => inscrits = int.tryParse(v) ?? 100000,
                ),
                const SizedBox(height: 20),
                NationalButton(
                  label: 'Créer l\'élection',
                  icon: Icons.add_circle,
                  isGreen: true,
                  onPressed: () async {
                    if (titreCtrl.text.trim().isEmpty) return;
                    final election = Election(
                      titre: titreCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                      type: type,
                      status: ElectionStatus.brouillon,
                      dateDebut: dateDebut,
                      dateFin: dateFin,
                      province: province,
                      totalElecteursInscrits: inscrits,
                      creePar: provider.currentUser?.id ?? '',
                    );
                    await provider.creerElection(election);
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Élection créée avec succès'),
                          backgroundColor: AppColors.vert,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final AppProvider provider;
  const _DashboardTab({required this.provider});

  @override
  Widget build(BuildContext context) {
    final elections = provider.elections;
    final totalVotes =
        elections.fold<int>(0, (sum, e) => sum + e.totalVotes);
    final totalInscrits =
        elections.fold<int>(0, (sum, e) => sum + e.totalElecteursInscrits);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Bannière admin
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.noir, Color(0xFF2D2D2D)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.or.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.admin_panel_settings,
                    color: AppColors.or, size: 32),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bonjour, ${provider.currentUser?.prenom ?? 'Admin'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(
                      'Panneau d\'administration CENI',
                      style: TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Vue d\'ensemble'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: 'Élections',
                value: '${elections.length}',
                icon: Icons.ballot,
                color: AppColors.rouge,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                title: 'En cours',
                value: '${provider.electionsActives.length}',
                icon: Icons.play_circle,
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
                title: 'Votes totaux',
                value: NumberFormat.compact(locale: 'fr').format(totalVotes),
                icon: Icons.how_to_vote,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                title: 'Inscrits',
                value:
                    NumberFormat.compact(locale: 'fr').format(totalInscrits),
                icon: Icons.people,
                color: Colors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Actions rapides'),
        const SizedBox(height: 10),
        _AdminAction(
          icon: Icons.play_arrow,
          title: 'Ouvrir une élection',
          subtitle: 'Passer une élection en statut "En cours"',
          color: AppColors.vert,
          onTap: () => _quickStatus(context, provider, ElectionStatus.enCours),
        ),
        _AdminAction(
          icon: Icons.stop,
          title: 'Clôturer une élection',
          subtitle: 'Terminer une élection et publier les résultats',
          color: AppColors.rouge,
          onTap: () =>
              _quickStatus(context, provider, ElectionStatus.terminee),
        ),
        _AdminAction(
          icon: Icons.schedule,
          title: 'Programmer une élection',
          subtitle: 'Mettre une élection en statut "Programmée"',
          color: Colors.blue,
          onTap: () =>
              _quickStatus(context, provider, ElectionStatus.programmee),
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Activité récente'),
        const SizedBox(height: 8),
        ...provider.votes.reversed.take(5).map((v) {
          final election = provider.getElection(v.electionId);
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.vertClair,
              child: const Icon(Icons.how_to_vote,
                  color: AppColors.vert, size: 18),
            ),
            title: Text(
              'Vote enregistré — ${election?.titre ?? v.electionId}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              'Hash: ${v.hash} · ${DateFormat('dd/MM HH:mm').format(v.horodatage)}',
              style: const TextStyle(fontSize: 11),
            ),
            dense: true,
          );
        }),
        if (provider.votes.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Aucun vote enregistré pour le moment.',
              style: TextStyle(color: AppColors.grisFonce),
            ),
          ),
        const SizedBox(height: 80),
      ],
    );
  }

  void _quickStatus(
      BuildContext context, AppProvider provider, ElectionStatus status) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Sélectionner une élection → ${status.label}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 12),
          ...provider.elections.map((e) => ListTile(
                leading: Text(e.type.icon, style: const TextStyle(fontSize: 24)),
                title: Text(e.titre, style: const TextStyle(fontSize: 14)),
                subtitle: StatusBadge(status: e.status),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  await provider.modifierStatutElection(e.id, status);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            '"${e.titre}" → ${status.label}'),
                        backgroundColor: AppColors.vert,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              )),
        ],
      ),
    );
  }
}

class _ElectionsTab extends StatelessWidget {
  final AppProvider provider;
  const _ElectionsTab({required this.provider});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.elections.length,
      itemBuilder: (_, i) {
        final e = provider.elections[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
              ),
            ],
          ),
          child: ExpansionTile(
            leading: Text(e.type.icon, style: const TextStyle(fontSize: 28)),
            title: Text(
              e.titre,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: StatusBadge(status: e.status),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: [
                    _AdminInfo(
                        'Votes',
                        '${NumberFormat('#,###', 'fr').format(e.totalVotes)} / ${NumberFormat('#,###', 'fr').format(e.totalElecteursInscrits)}'),
                    _AdminInfo('Candidats', '${e.candidats.length}'),
                    _AdminInfo('Participation',
                        '${e.tauxParticipation.toStringAsFixed(1)}%'),
                    _AdminInfo(
                        'Période',
                        '${DateFormat('dd/MM/yy').format(e.dateDebut)} - ${DateFormat('dd/MM/yy').format(e.dateFin)}'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ElectionStatus.values
                          .where((s) => s != e.status)
                          .map((s) => ActionChip(
                                label: Text(s.label,
                                    style: const TextStyle(fontSize: 11)),
                                onPressed: () => provider
                                    .modifierStatutElection(e.id, s),
                                backgroundColor: AppColors.vertClair,
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ElecteursTab extends StatelessWidget {
  final AppProvider provider;
  const _ElecteursTab({required this.provider});

  @override
  Widget build(BuildContext context) {
    // Demo: show current users + stats
    final users = [
      if (provider.currentUser != null) provider.currentUser!,
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(title: 'Statistiques électeurs'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: 'Inscrits (démo)',
                value: '4.85M',
                icon: Icons.people,
                color: AppColors.vert,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                title: 'Vérifiés',
                value: '98.2%',
                icon: Icons.verified,
                color: Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: 'Hommes',
                value: '48.5%',
                icon: Icons.man,
                color: AppColors.rouge,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                title: 'Femmes',
                value: '51.5%',
                icon: Icons.woman,
                color: Colors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Répartition par province (top)'),
        const SizedBox(height: 8),
        ...[
          ('Gitega', 425000),
          ('Bujumbura Mairie', 380000),
          ('Ngozi', 360000),
          ('Kayanza', 310000),
          ('Kirundo', 290000),
        ].map((p) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on,
                      size: 18, color: AppColors.rouge),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(p.$1,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  Text(
                    NumberFormat('#,###', 'fr').format(p.$2),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.vert,
                    ),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 24),
        if (users.isNotEmpty) ...[
          const SectionHeader(title: 'Utilisateurs connectés'),
          ...users.map((u) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.rougeClair,
                  child: Text(u.initiales,
                      style: const TextStyle(
                          color: AppColors.rouge, fontWeight: FontWeight.w700)),
                ),
                title: Text(u.nomComplet),
                subtitle: Text('${u.role.name} · ${u.province}'),
                trailing: u.estVerifie
                    ? const Icon(Icons.verified, color: AppColors.vert)
                    : null,
              )),
        ],
        const SizedBox(height: 80),
      ],
    );
  }
}

class _AdminAction extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color color;
  final VoidCallback onTap;

  const _AdminAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        tileColor: Colors.white,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _AdminInfo extends StatelessWidget {
  final String label, value;
  const _AdminInfo(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(fontSize: 13, color: AppColors.grisFonce)),
          const Spacer(),
          Text(value,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
