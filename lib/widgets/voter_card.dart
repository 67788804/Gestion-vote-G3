import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import 'common_widgets.dart';

/// Carte d'électeur réaliste style CENI Burundi (recto / verso)
class VoterCardWidget extends StatefulWidget {
  final User user;
  final bool showFlip;
  final VoidCallback? onShare;

  const VoterCardWidget({
    super.key,
    required this.user,
    this.showFlip = true,
    this.onShare,
  });

  @override
  State<VoterCardWidget> createState() => _VoterCardWidgetState();
}

class _VoterCardWidgetState extends State<VoterCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _showFront = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    if (!widget.showFlip) return;
    if (_showFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    setState(() => _showFront = !_showFront);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: _flip,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              final angle = _animation.value * 3.14159;
              final isFront = angle < 1.5708;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(angle),
                child: isFront
                    ? _CardFront(user: widget.user)
                    : Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..rotateY(3.14159),
                        child: _CardBack(user: widget.user),
                      ),
              );
            },
          ),
        ),
        if (widget.showFlip) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
                onPressed: _flip,
                icon: const Icon(Icons.flip, size: 18),
                label: Text(_showFront ? 'Voir le verso' : 'Voir le recto'),
                style: TextButton.styleFrom(foregroundColor: AppColors.rouge),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: widget.user.numeroCarteElecteur),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('NCE copié dans le presse-papiers'),
                      behavior: SnackBarBehavior.floating,
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Copier NCE'),
                style: TextButton.styleFrom(foregroundColor: AppColors.vert),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CardFront extends StatelessWidget {
  final User user;
  const _CardFront({required this.user});

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd/MM/yyyy');
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 400),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Bandeau tricolore
            SizedBox(
              height: 6,
              child: Row(
                children: [
                  Expanded(child: Container(color: AppColors.rouge)),
                  Expanded(child: Container(color: Colors.white)),
                  Expanded(child: Container(color: AppColors.vert)),
                ],
              ),
            ),
            // Corps carte
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1A1A2E),
                    Color(0xFF16213E),
                    Color(0xFF0F3460),
                  ],
                ),
              ),
              child: Column(
                children: [
                  // En-tête : logos aux extrémités, texte au centre
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Logo gauche
                      const BurundiFlagWidget(size: 36),
                      const SizedBox(width: 8),
                      // Texte centré
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'RÉPUBLIQUE DU BURUNDI',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.or,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'COMMISSION ÉLECTORALE NATIONALE',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 8,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'CARTE D\'ÉLECTEUR',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Logo / badge droite
                      user.estVerifie
                          ? Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.vert.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AppColors.vert, width: 1.5),
                              ),
                              child: const Icon(Icons.verified,
                                  color: AppColors.vert, size: 20),
                            )
                          : const BurundiFlagWidget(size: 36),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Photo (gauche) + Identité (droite) — 2 moitiés égales
                  SizedBox(
                    height: 148,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── MOITIÉ GAUCHE : PHOTO ──
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.or.withValues(alpha: 0.65),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  user.genre == Genre.feminin
                                      ? 'assets/images/default_photo_f.png'
                                      : 'assets/images/default_photo.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: const Color(0xFFE8ECF1),
                                    child: const Icon(
                                      Icons.person,
                                      size: 64,
                                      color: Color(0xFF9AA3B2),
                                    ),
                                  ),
                                ),
                                // léger dégradé bas
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    height: 28,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withValues(alpha: 0.45),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 6,
                                  bottom: 5,
                                  child: Text(
                                    user.initiales,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // ── MOITIÉ DROITE : IDENTITÉ ──
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _Field(
                                  label: 'NOM',
                                  value: user.nom.toUpperCase(),
                                  highlight: true,
                                ),
                                _Field(
                                  label: 'PRÉNOM',
                                  value: user.prenom +
                                      (user.postNom != null
                                          ? ' ${user.postNom}'
                                          : ''),
                                ),
                                _Field(
                                  label: 'NÉ(E) LE',
                                  value:
                                      '${df.format(user.dateNaissance)} · ${user.lieuNaissance ?? user.province}',
                                ),
                                _Field(
                                  label: 'GENRE',
                                  value:
                                      '${user.genre.label} · ${user.nationalite ?? "Burundaise"}',
                                ),
                                _Field(
                                  label: 'NCE',
                                  value: user.numeroCarteElecteur,
                                  highlight: true,
                                  gold: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Localisation
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _MiniField(
                                label: 'PROVINCE',
                                value: user.province,
                              ),
                            ),
                            Expanded(
                              child: _MiniField(
                                label: 'COMMUNE',
                                value: user.commune,
                              ),
                            ),
                            Expanded(
                              child: _MiniField(
                                label: 'COLLINE',
                                value: user.colline,
                              ),
                            ),
                          ],
                        ),
                        if (user.codeBureau != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _MiniField(
                                  label: 'BUREAU DE VOTE',
                                  value: user.bureauVoteAssigne ?? '—',
                                ),
                              ),
                              _MiniField(
                                label: 'CODE BV',
                                value: user.codeBureau ?? '—',
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Bas de carte
                  Row(
                    children: [
                      if (user.dateEmissionCarte != null)
                        Expanded(
                          child: Text(
                            'Émise: ${df.format(user.dateEmissionCarte!)}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 9,
                            ),
                          ),
                        ),
                      if (user.dateExpirationCarte != null)
                        Text(
                          'Exp: ${df.format(user.dateExpirationCarte!)}',
                          style: TextStyle(
                            color: user.carteValide
                                ? AppColors.vert
                                : AppColors.rouge,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      const SizedBox(width: 8),
                      // Badges
                      if (user.biometrieEnrolee)
                        _TinyBadge(icon: Icons.fingerprint, label: 'BIO'),
                      if (user.estDiaspora)
                        _TinyBadge(icon: Icons.public, label: 'DIA'),
                      if (user.otpVerifie)
                        _TinyBadge(icon: Icons.sms, label: 'OTP'),
                    ],
                  ),
                ],
              ),
            ),
            // Bandeau bas
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 5),
              color: AppColors.rouge,
              child: const Text(
                'CENI · Uburundi Bwacu · Votez librement',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  final User user;
  const _CardBack({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 400),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color(0xFF0F3460),
                Color(0xFF16213E),
                Color(0xFF1A1A2E),
              ],
            ),
          ),
          child: Column(
            children: [
              const Text(
                'VERSO — VÉRIFICATION',
                style: TextStyle(
                  color: AppColors.or,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // QR Code
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: QrImageView(
                      data: user.carteQrPayload,
                      version: QrVersions.auto,
                      size: 110,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: Color(0xFF1A1A2E),
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (user.numeroCNI != null)
                          _Field(label: 'N° CNI', value: user.numeroCNI!, gold: true),
                        if (user.nomPere != null)
                          _Field(label: 'PÈRE', value: user.nomPere!),
                        if (user.nomMere != null)
                          _Field(label: 'MÈRE', value: user.nomMere!),
                        if (user.profession != null)
                          _Field(label: 'PROFESSION', value: user.profession!),
                        if (user.groupeSanguin != null)
                          _Field(label: 'SANG', value: user.groupeSanguin!),
                        if (user.estDiaspora) ...[
                          _Field(
                            label: 'RÉSIDENCE',
                            value: '${user.villeResidence ?? ""}, ${user.paysResidence ?? ""}',
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Score confiance
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.shield,
                      color: user.scoreConfiance >= 75
                          ? AppColors.vert
                          : Colors.orange,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Score de confiance : ${user.scoreConfiance}/100',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Niveau : ${user.niveauConfiance}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Progress ring mini
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: CircularProgressIndicator(
                        value: user.scoreConfiance / 100,
                        strokeWidth: 3,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation(
                          user.scoreConfiance >= 75
                              ? AppColors.vert
                              : Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Mentions légales
              Text(
                'Cette carte est personnelle et incessible. Toute falsification '
                'est punie par la loi. En cas de perte, contactez la CENI.\n'
                'Scannez le QR pour vérifier l\'authenticité.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 8,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'ID: ${user.id.substring(0, 8).toUpperCase()} · CENI-BI-2026',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 8,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  final bool gold;

  const _Field({
    required this.label,
    required this.value,
    this.highlight = false,
    this.gold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 8,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: gold ? AppColors.or : Colors.white,
              fontSize: highlight ? 13 : 11,
              fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
              letterSpacing: gold ? 0.5 : 0,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _MiniField extends StatelessWidget {
  final String label;
  final String value;
  const _MiniField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 7,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _TinyBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _TinyBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 4),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.vert.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.vert.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: AppColors.vert),
          const SizedBox(width: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.vert,
              fontSize: 8,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
