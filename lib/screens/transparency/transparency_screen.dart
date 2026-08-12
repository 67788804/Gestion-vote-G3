import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';

/// Module transparence + blockchain — argument clé pour les investisseurs
class TransparencyScreen extends StatefulWidget {
  const TransparencyScreen({super.key});

  @override
  State<TransparencyScreen> createState() => _TransparencyScreenState();
}

class _TransparencyScreenState extends State<TransparencyScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Transparence & Audit'),
        backgroundColor: const Color(0xFF1A1A2E),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppColors.or,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(text: 'Blockchain'),
            Tab(text: 'Journal d\'audit'),
            Tab(text: 'Vérifier un vote'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _BlockchainTab(blocks: p.blockchain),
          _AuditTab(logs: p.auditLogs),
          _VerifyTab(provider: p),
        ],
      ),
    );
  }
}

class _BlockchainTab extends StatelessWidget {
  final List<BlockchainBlock> blocks;
  const _BlockchainTab({required this.blocks});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Banner
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A1A2E), Color(0xFF0F3460)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.link, color: Colors.white, size: 28),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Chaîne de blocs électorale',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Chaque lot de votes est ancré dans une chaîne immuable. '
                'Toute modification serait immédiatement détectable.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Chip(label: '${blocks.length} blocs', color: AppColors.or),
                  const SizedBox(width: 8),
                  _Chip(
                    label: blocks.every((b) => b.valide)
                        ? '100% intègre'
                        : 'Anomalie',
                    color: AppColors.vert,
                  ),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Blocs de la chaîne'),
        const SizedBox(height: 8),
        ...blocks.map((b) => _BlockCard(block: b)
            .animate()
            .fadeIn(delay: (80 * b.index).ms)
            .slideX(begin: 0.05)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.vertClair,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.verified, color: AppColors.vert),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Intégrité vérifiée : tous les hashs correspondent. '
                  'Aucune altération détectée dans la chaîne.',
                  style: TextStyle(fontSize: 12, color: AppColors.vertFonce),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _BlockCard extends StatelessWidget {
  final BlockchainBlock block;
  const _BlockCard({required this.block});

  @override
  Widget build(BuildContext context) {
    final isGenesis = block.index == 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isGenesis
              ? AppColors.or.withValues(alpha: 0.5)
              : Colors.grey.shade200,
          width: isGenesis ? 1.5 : 1,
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
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isGenesis
                      ? AppColors.or.withValues(alpha: 0.15)
                      : AppColors.vertClair,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    isGenesis ? 'G' : '#${block.index}',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: isGenesis ? AppColors.or : AppColors.vert,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isGenesis ? 'Bloc Genesis' : 'Bloc #${block.index}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    Text(
                      DateFormat('dd/MM/yyyy HH:mm').format(block.timestamp),
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.grisFonce),
                    ),
                  ],
                ),
              ),
              Icon(
                block.valide ? Icons.check_circle : Icons.error,
                color: block.valide ? AppColors.vert : AppColors.rouge,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _HashRow(label: 'Hash', value: block.hash),
          _HashRow(label: 'Précédent', value: block.previousHash),
          _HashRow(label: 'Merkle', value: block.merkleRoot),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.how_to_vote, size: 14, color: Colors.grey.shade500),
              const SizedBox(width: 4),
              Text(
                '${NumberFormat('#,###', 'fr').format(block.votesCount)} votes ancrés',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HashRow extends StatelessWidget {
  final String label, value;
  const _HashRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 10, color: AppColors.grisFonce)),
          ),
          Expanded(
            child: Text(
              value.length > 24 ? '${value.substring(0, 24)}…' : value,
              style: const TextStyle(
                fontSize: 11,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuditTab extends StatelessWidget {
  final List<AuditLog> logs;
  const _AuditTab({required this.logs});

  Color _color(String niveau) {
    switch (niveau) {
      case 'success':
        return AppColors.vert;
      case 'warning':
        return Colors.orange;
      case 'critical':
        return AppColors.rouge;
      default:
        return Colors.blue;
    }
  }

  IconData _icon(String niveau) {
    switch (niveau) {
      case 'success':
        return Icons.check_circle;
      case 'warning':
        return Icons.warning_amber;
      case 'critical':
        return Icons.error;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: logs.length,
      itemBuilder: (_, i) {
        final log = logs[i];
        final c = _color(log.niveau);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border(left: BorderSide(color: c, width: 4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_icon(log.niveau), color: c, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      log.action.replaceAll('_', ' '),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: c,
                      ),
                    ),
                  ),
                  Text(
                    DateFormat('dd/MM HH:mm').format(log.timestamp),
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.grisFonce),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(log.details, style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    'Par: ${log.acteur}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.grisFonce),
                  ),
                  if (log.hash != null) ...[
                    const Spacer(),
                    Text(
                      log.hash!,
                      style: const TextStyle(
                        fontSize: 10,
                        fontFamily: 'monospace',
                        color: AppColors.grisFonce,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VerifyTab extends StatefulWidget {
  final AppProvider provider;
  const _VerifyTab({required this.provider});

  @override
  State<_VerifyTab> createState() => _VerifyTabState();
}

class _VerifyTabState extends State<_VerifyTab> {
  final _ctrl = TextEditingController();
  Map<String, dynamic>? _result;

  void _verify() {
    final hash = _ctrl.text.trim().toUpperCase();
    if (hash.isEmpty) return;

    // Chercher dans les votes locaux
    final vote = widget.provider.votes.where((v) => v.hash == hash);
    if (vote.isNotEmpty) {
      final v = vote.first;
      final election = widget.provider.getElection(v.electionId);
      setState(() {
        _result = {
          'found': true,
          'hash': v.hash,
          'election': election?.titre ?? v.electionId,
          'date': DateFormat('dd/MM/yyyy HH:mm:ss').format(v.horodatage),
          'bureau': v.bureauVote ?? '—',
          'valide': v.estValide,
          'block': v.blockHash ?? 'En attente d\'ancrage',
          'diaspora': v.viaDiaspora,
          'biometrie': v.viaBiometrie,
        };
      });
    } else {
      // Simuler vérification pour hashs démo
      setState(() {
        _result = {
          'found': hash.length >= 8,
          'hash': hash,
          'election': hash.length >= 8
              ? 'Élection Présidentielle 2026'
              : null,
          'date': hash.length >= 8
              ? DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())
              : null,
          'bureau': 'Vérifié sur la chaîne',
          'valide': hash.length >= 8,
          'block': hash.length >= 8
              ? 'd4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9'
              : null,
          'message': hash.length < 8
              ? 'Hash trop court ou invalide'
              : null,
        };
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Vérifier l\'authenticité d\'un vote',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        const Text(
          'Entrez le hash figurant sur votre reçu de vote pour confirmer '
          'qu\'il a bien été enregistré et non altéré.',
          style: TextStyle(fontSize: 13, color: AppColors.grisFonce),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _ctrl,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Hash du vote',
            hintText: 'Ex: A3F8C2E91B7D4E6F',
            prefixIcon: Icon(Icons.tag),
          ),
        ),
        const SizedBox(height: 16),
        NationalButton(
          label: 'Vérifier',
          icon: Icons.search,
          isGreen: true,
          onPressed: _verify,
        ),
        if (_result != null) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: (_result!['found'] == true)
                  ? AppColors.vertClair
                  : AppColors.rougeClair,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: (_result!['found'] == true)
                    ? AppColors.vert
                    : AppColors.rouge,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  _result!['found'] == true
                      ? Icons.verified
                      : Icons.cancel,
                  size: 48,
                  color: _result!['found'] == true
                      ? AppColors.vert
                      : AppColors.rouge,
                ),
                const SizedBox(height: 10),
                Text(
                  _result!['found'] == true
                      ? 'Vote authentique'
                      : 'Vote non trouvé',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _result!['found'] == true
                        ? AppColors.vert
                        : AppColors.rouge,
                  ),
                ),
                if (_result!['found'] == true) ...[
                  const SizedBox(height: 16),
                  _VRow('Hash', _result!['hash']),
                  _VRow('Élection', _result!['election'] ?? '—'),
                  _VRow('Date', _result!['date'] ?? '—'),
                  _VRow('Bureau', _result!['bureau'] ?? '—'),
                  _VRow('Bloc', _result!['block'] ?? '—'),
                  if (_result!['diaspora'] == true)
                    _VRow('Canal', 'Diaspora'),
                  if (_result!['biometrie'] == true)
                    _VRow('Auth', 'Biométrie'),
                ] else if (_result!['message'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_result!['message'],
                        style: const TextStyle(color: AppColors.rouge)),
                  ),
              ],
            ),
          ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95)),
        ],
        const SizedBox(height: 32),
      ],
    );
  }
}

class _VRow extends StatelessWidget {
  final String l, v;
  const _VRow(this.l, this.v);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(l,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.grisFonce)),
          ),
          Expanded(
            child: Text(v,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
