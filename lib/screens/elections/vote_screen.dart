import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';

class VoteScreen extends StatefulWidget {
  final String electionId;
  const VoteScreen({super.key, required this.electionId});

  @override
  State<VoteScreen> createState() => _VoteScreenState();
}

class _VoteScreenState extends State<VoteScreen> {
  String? _selectedCandidatId;
  int _step = 0; // 0=choix, 1=confirmation, 2=succès
  String? _voteHash;
  bool _confirmed = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final election = provider.getElection(widget.electionId);

    if (election == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Voter')),
        body: const EmptyState(
          icon: Icons.error_outline,
          title: 'Élection introuvable',
          subtitle: '',
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: Text(_step == 2 ? 'Vote confirmé' : 'Bureau de vote électronique'),
        backgroundColor: _step == 2 ? AppColors.vert : AppColors.rouge,
        leading: _step == 2
            ? const SizedBox.shrink()
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
      ),
      body: _step == 0
          ? _buildChoix(election, provider)
          : _step == 1
              ? _buildConfirmation(election, provider)
              : _buildSucces(election, provider),
    );
  }

  Widget _buildChoix(Election election, AppProvider provider) {
    return Column(
      children: [
        // Bannière
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: AppColors.rougeClair,
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.rouge, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Sélectionnez un candidat puis confirmez. Votre vote est secret et définitif.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.rougeFonce.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Titre élection
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(election.type.icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  election.titre,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Liste candidats
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: election.candidats.length,
            itemBuilder: (_, i) {
              final c = election.candidats[i];
              return CandidatCard(
                candidat: c,
                isSelected: _selectedCandidatId == c.id,
                onTap: () => setState(() => _selectedCandidatId = c.id),
              );
            },
          ),
        ),
        // Bouton
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: NationalButton(
              label: 'Continuer',
              icon: Icons.arrow_forward,
              isGreen: true,
              onPressed: _selectedCandidatId == null
                  ? null
                  : () => setState(() => _step = 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmation(Election election, AppProvider provider) {
    final candidat =
        election.candidats.firstWhere((c) => c.id == _selectedCandidatId);
    Color partiColor = AppColors.grisFonce;
    if (candidat.couleurParti != null) {
      try {
        partiColor = Color(
            int.parse(candidat.couleurParti!.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.how_to_vote, size: 56, color: AppColors.vert)
                    .animate()
                    .scale(duration: 500.ms, curve: Curves.elasticOut),
                const SizedBox(height: 16),
                const Text(
                  'Confirmez votre choix',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Vérifiez attentivement avant de valider.\nCe choix est définitif et ne pourra pas être modifié.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.grisFonce,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 28),

                // Carte candidat sélectionné
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.vert, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.vert.withValues(alpha: 0.15),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: partiColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            '${candidat.numeroBulletin}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 24,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: partiColor.withValues(alpha: 0.15),
                        child: Text(
                          candidat.initiales,
                          style: TextStyle(
                            color: partiColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        candidat.nomComplet.trim().isEmpty
                            ? candidat.nom
                            : candidat.nomComplet,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (candidat.parti != null) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: partiColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            candidat.parti!,
                            style: TextStyle(
                              color: partiColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                      if (candidat.slogan != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          '"${candidat.slogan}"',
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Colors.grey.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

                const SizedBox(height: 24),

                // Checkbox confirmation
                GestureDetector(
                  onTap: () => setState(() => _confirmed = !_confirmed),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _confirmed
                          ? AppColors.vertClair
                          : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _confirmed
                            ? AppColors.vert
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _confirmed
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: _confirmed
                              ? AppColors.vert
                              : AppColors.grisFonce,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Je confirme que ce choix reflète librement ma volonté et que je vote en mon âme et conscience.',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.rougeClair,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning_amber,
                          color: AppColors.rouge, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Attention : une fois validé, votre vote ne pourra plus être modifié.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.rougeFonce,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Boutons
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: NationalButton(
                    label: 'Modifier',
                    onPressed: () => setState(() {
                      _step = 0;
                      _confirmed = false;
                    }),
                    isOutlined: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: NationalButton(
                    label: 'Confirmer mon vote',
                    icon: Icons.verified_user,
                    isGreen: true,
                    isLoading: provider.isLoading,
                    onPressed: !_confirmed
                        ? null
                        : () => _submitVote(provider),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitVote(AppProvider provider) async {
    final result = await provider.voter(
      electionId: widget.electionId,
      candidatId: _selectedCandidatId!,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        _voteHash = result['hash'] as String?;
        _step = 2;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Erreur'),
          backgroundColor: AppColors.rouge,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildSucces(Election election, AppProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.vertClair,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.vert.withValues(alpha: 0.3),
                  blurRadius: 24,
                ),
              ],
            ),
            child: const Icon(Icons.check_circle,
                    color: AppColors.vert, size: 64)
                .animate()
                .scale(duration: 600.ms, curve: Curves.elasticOut),
          ),
          const SizedBox(height: 24),
          const Text(
            'Vote enregistré !',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: AppColors.vert,
            ),
          ).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 8),
          Text(
            'Murakoze ${provider.currentUser?.prenom} !\nVotre voix compte pour le Burundi.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.grisFonce,
              height: 1.4,
            ),
          ).animate().fadeIn(delay: 500.ms),
          const SizedBox(height: 28),

          // Reçu
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'REÇU DE VOTE ÉLECTRONIQUE',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    letterSpacing: 1,
                    color: AppColors.grisFonce,
                  ),
                ),
                const Divider(height: 24),
                _ReceiptRow(label: 'Élection', value: election.titre),
                _ReceiptRow(
                  label: 'Électeur',
                  value: provider.currentUser?.nomComplet ?? '',
                ),
                _ReceiptRow(
                  label: 'NCE',
                  value: provider.currentUser?.numeroCarteElecteur ?? '',
                ),
                _ReceiptRow(
                  label: 'Date',
                  value: DateTime.now()
                      .toString()
                      .substring(0, 19)
                      .replaceFirst('T', ' '),
                ),
                _ReceiptRow(
                  label: 'Bureau',
                  value:
                      '${provider.currentUser?.commune}, ${provider.currentUser?.province}',
                ),
                const Divider(height: 24),
                const Text(
                  'Hash de vérification',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.grisFonce,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.vertClair,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _voteHash ?? '—',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      letterSpacing: 2,
                      color: AppColors.vertFonce,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_voteHash != null)
                  QrImageView(
                    data:
                        'VOTE-BI|${election.id}|$_voteHash|${provider.currentUser?.id}',
                    version: QrVersions.auto,
                    size: 140,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: AppColors.noir,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AppColors.noir,
                    ),
                  ),
                const SizedBox(height: 8),
                const Text(
                  'Scannez pour vérifier l\'authenticité',
                  style: TextStyle(fontSize: 11, color: AppColors.grisFonce),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1),

          const SizedBox(height: 16),
          // Note secret
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.lock, color: Colors.blue.shade700, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Votre choix de candidat reste secret. Seul le hash de confirmation est stocké de manière traçable.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),
          NationalButton(
            label: 'Retour à l\'accueil',
            icon: Icons.home,
            isGreen: true,
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
          const SizedBox(height: 12),
          NationalButton(
            label: 'Voir les résultats',
            isOutlined: true,
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label, value;
  const _ReceiptRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.grisFonce,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
