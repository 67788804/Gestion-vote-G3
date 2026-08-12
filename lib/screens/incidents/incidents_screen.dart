import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';
import '../../data/provinces.dart';

class IncidentsScreen extends StatelessWidget {
  const IncidentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final incidents = p.incidents;

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Signalements'),
        actions: [
          if (p.isAdmin || p.isObservateur)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${incidents.where((i) => i.status == IncidentStatus.ouvert).length} ouverts',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showReportSheet(context, p),
        backgroundColor: AppColors.rouge,
        icon: const Icon(Icons.report, color: Colors.white),
        label: const Text('Signaler',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: incidents.isEmpty
          ? const EmptyState(
              icon: Icons.shield_outlined,
              title: 'Aucun signalement',
              subtitle:
                  'Signalez toute irrégularité pour protéger l\'intégrité du scrutin.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: incidents.length,
              itemBuilder: (_, i) => _IncidentCard(
                incident: incidents[i],
                isAdmin: p.isAdmin,
                onStatusChange: p.isAdmin
                    ? (s) => p.updateIncidentStatus(incidents[i].id, s)
                    : null,
              ),
            ),
    );
  }

  void _showReportSheet(BuildContext context, AppProvider p) {
    final titreCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    IncidentType type = IncidentType.irregularite;
    String? province;
    bool anonyme = false;
    int priorite = 3;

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
            top: 20,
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
                const Text('Nouveau signalement',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text(
                  'Votre signalement est traité par la CENI sous 48h.',
                  style: TextStyle(fontSize: 12, color: AppColors.grisFonce),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<IncidentType>(
                  value: type,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: IncidentType.values
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text('${t.icon} ${t.label}'),
                          ))
                      .toList(),
                  onChanged: (v) => setModal(() => type = v!),
                ),
                const SizedBox(height: 12),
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
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description détaillée *',
                    prefixIcon: Icon(Icons.description),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: province,
                  decoration: const InputDecoration(
                    labelText: 'Province',
                    prefixIcon: Icon(Icons.map),
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('—')),
                    ...BurundiData.provinces.map(
                        (x) => DropdownMenuItem(value: x, child: Text(x))),
                  ],
                  onChanged: (v) => setModal(() => province = v),
                ),
                const SizedBox(height: 12),
                Text('Priorité: $priorite / 5',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Slider(
                  value: priorite.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  activeColor: AppColors.rouge,
                  label: '$priorite',
                  onChanged: (v) => setModal(() => priorite = v.round()),
                ),
                SwitchListTile(
                  value: anonyme,
                  onChanged: (v) => setModal(() => anonyme = v),
                  activeColor: AppColors.vert,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Signalement anonyme',
                      style: TextStyle(fontSize: 14)),
                  subtitle: const Text(
                      'Votre identité ne sera pas visible',
                      style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(height: 12),
                NationalButton(
                  label: 'Envoyer le signalement',
                  icon: Icons.send,
                  onPressed: () {
                    if (titreCtrl.text.trim().isEmpty ||
                        descCtrl.text.trim().isEmpty) {
                      return;
                    }
                    p.signaleIncident(Incident(
                      type: type,
                      titre: titreCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                      province: province,
                      signalePar: anonyme
                          ? 'Anonyme'
                          : (p.currentUser?.nomComplet ?? 'Citoyen'),
                      anonyme: anonyme,
                      priorite: priorite,
                    ));
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Signalement envoyé. Merci pour votre vigilance.'),
                        backgroundColor: AppColors.vert,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IncidentCard extends StatelessWidget {
  final Incident incident;
  final bool isAdmin;
  final void Function(IncidentStatus)? onStatusChange;

  const _IncidentCard({
    required this.incident,
    this.isAdmin = false,
    this.onStatusChange,
  });

  Color get _statusColor {
    switch (incident.status) {
      case IncidentStatus.ouvert:
        return AppColors.rouge;
      case IncidentStatus.enCours:
        return Colors.orange;
      case IncidentStatus.resolu:
        return AppColors.vert;
      case IncidentStatus.rejete:
        return AppColors.grisFonce;
    }
  }

  String get _statusLabel {
    switch (incident.status) {
      case IncidentStatus.ouvert:
        return 'Ouvert';
      case IncidentStatus.enCours:
        return 'En cours';
      case IncidentStatus.resolu:
        return 'Résolu';
      case IncidentStatus.rejete:
        return 'Rejeté';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(
          left: BorderSide(
            color: incident.priorite >= 4 ? AppColors.rouge : Colors.orange,
            width: 4,
          ),
        ),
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
              Text(incident.type.icon, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(incident.titre,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(_statusLabel,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(incident.description,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.grisTexte, height: 1.35)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _Info(Icons.category, incident.type.label),
              if (incident.province != null)
                _Info(Icons.location_on, incident.province!),
              if (incident.bureauVote != null)
                _Info(Icons.account_balance, incident.bureauVote!),
              _Info(Icons.flag, 'P${incident.priorite}'),
              _Info(Icons.access_time,
                  DateFormat('dd/MM HH:mm').format(incident.date)),
              _Info(
                Icons.person,
                incident.anonyme ? 'Anonyme' : incident.signalePar,
              ),
            ],
          ),
          if (isAdmin && onStatusChange != null) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              children: IncidentStatus.values
                  .where((s) => s != incident.status)
                  .map((s) => ActionChip(
                        label: Text(_labelOf(s),
                            style: const TextStyle(fontSize: 11)),
                        onPressed: () => onStatusChange!(s),
                        backgroundColor: AppColors.vertClair,
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  String _labelOf(IncidentStatus s) {
    switch (s) {
      case IncidentStatus.ouvert:
        return 'Ouvert';
      case IncidentStatus.enCours:
        return 'En cours';
      case IncidentStatus.resolu:
        return 'Résolu';
      case IncidentStatus.rejete:
        return 'Rejeté';
    }
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Info(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.grisFonce),
        const SizedBox(width: 3),
        Text(text,
            style: const TextStyle(fontSize: 11, color: AppColors.grisFonce)),
      ],
    );
  }
}
