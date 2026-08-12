import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/voter_card.dart';
import '../../providers/app_provider.dart';
import '../../models/models.dart';

class VoterCardScreen extends StatelessWidget {
  const VoterCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Carte d\'électeur')),
        body: const EmptyState(
          icon: Icons.badge_outlined,
          title: 'Non connecté',
          subtitle: 'Connectez-vous pour voir votre carte.',
        ),
      );
    }

    final df = DateFormat('dd MMMM yyyy', 'fr');

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Ma carte d\'électeur'),
        backgroundColor: const Color(0xFF1A1A2E),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Instructions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.vertClair,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.touch_app, color: AppColors.vert, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Touchez la carte pour basculer recto/verso. Présentez le QR au bureau de vote.',
                    style: TextStyle(fontSize: 12, color: AppColors.vertFonce),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(),
          const SizedBox(height: 20),

          // Carte
          VoterCardWidget(user: user)
              .animate()
              .fadeIn(delay: 150.ms)
              .slideY(begin: 0.1, end: 0),

          const SizedBox(height: 28),
          const SectionHeader(title: 'Statut de vérification'),
          const SizedBox(height: 10),

          _StatusRow(
            icon: Icons.verified_user,
            label: 'Identité vérifiée',
            ok: user.estVerifie,
            detail: user.estVerifie
                ? 'Validée par la CENI'
                : 'En attente de validation',
          ),
          _StatusRow(
            icon: Icons.fingerprint,
            label: 'Biométrie',
            ok: user.biometrieEnrolee,
            detail: user.biometrieEnrolee
                ? 'Empreintes enrôlées'
                : 'Non enrôlée — allez au bureau CENI',
          ),
          _StatusRow(
            icon: Icons.sms,
            label: 'Téléphone OTP',
            ok: user.otpVerifie,
            detail: user.otpVerifie
                ? user.telephone
                : 'Numéro non vérifié',
          ),
          _StatusRow(
            icon: Icons.credit_card,
            label: 'Carte valide',
            ok: user.carteValide,
            detail: user.dateExpirationCarte != null
                ? 'Expire le ${df.format(user.dateExpirationCarte!)}'
                : 'Date d\'expiration non définie',
          ),
          _StatusRow(
            icon: Icons.how_to_reg,
            label: 'Éligibilité au vote',
            ok: user.estEligible,
            detail: user.estEligible
                ? 'Vous pouvez voter (${user.age} ans)'
                : 'Non éligible',
          ),
          if (user.estDiaspora)
            _StatusRow(
              icon: Icons.public,
              label: 'Statut diaspora',
              ok: true,
              detail: '${user.villeResidence}, ${user.paysResidence}',
            ),

          const SizedBox(height: 24),
          const SectionHeader(title: 'Détails d\'inscription'),
          const SizedBox(height: 10),
          _DetailCard(children: [
            _Detail('NCE', user.numeroCarteElecteur),
            if (user.numeroCNI != null) _Detail('CNI', user.numeroCNI!),
            _Detail('Nom officiel', user.nomOfficiel),
            _Detail('Date de naissance', df.format(user.dateNaissance)),
            if (user.lieuNaissance != null)
              _Detail('Lieu de naissance', user.lieuNaissance!),
            _Detail('Genre', user.genre.label),
            _Detail('Nationalité', user.nationalite ?? 'Burundaise'),
            if (user.profession != null)
              _Detail('Profession', user.profession!),
            _Detail('Province', user.province),
            _Detail('Commune', user.commune),
            _Detail('Colline', user.colline),
            if (user.zone != null) _Detail('Zone', user.zone!),
            if (user.adresse != null) _Detail('Adresse', user.adresse!),
            if (user.bureauVoteAssigne != null)
              _Detail('Bureau assigné', user.bureauVoteAssigne!),
            if (user.codeBureau != null)
              _Detail('Code bureau', user.codeBureau!),
            if (user.nomPere != null) _Detail('Père', user.nomPere!),
            if (user.nomMere != null) _Detail('Mère', user.nomMere!),
            if (user.groupeSanguin != null)
              _Detail('Groupe sanguin', user.groupeSanguin!),
            _Detail('Score confiance', '${user.scoreConfiance}/100 (${user.niveauConfiance})'),
            _Detail('Inscrit le', df.format(user.creeLe)),
          ]),

          const SizedBox(height: 20),
          NationalButton(
            label: 'Simuler enrôlement biométrique',
            icon: Icons.fingerprint,
            isGreen: true,
            onPressed: user.biometrieEnrolee
                ? null
                : () {
                    context.read<AppProvider>().enrollerBiometrie();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Biométrie enrôlée avec succès !'),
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

class _StatusRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool ok;
  final String detail;

  const _StatusRow({
    required this.icon,
    required this.label,
    required this.ok,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ok
              ? AppColors.vert.withValues(alpha: 0.3)
              : Colors.orange.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: ok ? AppColors.vert : Colors.orange, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                Text(detail,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.grisFonce)),
              ],
            ),
          ),
          Icon(
            ok ? Icons.check_circle : Icons.warning_amber,
            color: ok ? AppColors.vert : Colors.orange,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final List<Widget> children;
  const _DetailCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
      child: Column(children: children),
    );
  }
}

class _Detail extends StatelessWidget {
  final String label, value;
  const _Detail(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.grisFonce)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
