import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../data/demo_data.dart';

class AppProvider extends ChangeNotifier {
  User? _currentUser;
  List<Election> _elections = [];
  final List<Vote> _votes = [];
  List<AppNotification> _notifications = [];
  List<BureauVote> _bureaux = [];
  List<BlockchainBlock> _blockchain = [];
  List<Incident> _incidents = [];
  List<CivicLesson> _lessons = [];
  List<ImpactMetric> _impactMetrics = [];
  List<Partenaire> _partenaires = [];
  List<PointDiaspora> _pointsDiaspora = [];
  List<AuditLog> _auditLogs = [];
  final Set<String> _lessonsCompleted = {};
  int _civicPoints = 0;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _error;
  Set<String> _electionsVotees = {};
  int _blockCounter = 5;

  // Getters
  User? get currentUser => _currentUser;
  List<Election> get elections => _elections;
  List<Vote> get votes => _votes;
  List<AppNotification> get notifications => _notifications;
  List<BureauVote> get bureaux => _bureaux;
  List<BlockchainBlock> get blockchain => _blockchain;
  List<Incident> get incidents => _incidents;
  List<CivicLesson> get lessons => _lessons;
  List<ImpactMetric> get impactMetrics => _impactMetrics;
  List<Partenaire> get partenaires => _partenaires;
  List<PointDiaspora> get pointsDiaspora => _pointsDiaspora;
  List<AuditLog> get auditLogs => _auditLogs;
  Set<String> get lessonsCompleted => _lessonsCompleted;
  int get civicPoints => _civicPoints;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get error => _error;
  Set<String> get electionsVotees => _electionsVotees;

  List<Election> get electionsActives =>
      _elections.where((e) => e.status == ElectionStatus.enCours).toList();

  List<Election> get electionsProgrammees =>
      _elections.where((e) => e.status == ElectionStatus.programmee).toList();

  List<Election> get electionsTerminees =>
      _elections.where((e) => e.status == ElectionStatus.terminee).toList();

  int get notificationsNonLues =>
      _notifications.where((n) => !n.lue).length;

  bool aDejaVote(String electionId) => _electionsVotees.contains(electionId);

  bool get isAdmin => _currentUser?.role == UserRole.administrateur;
  bool get isObservateur => _currentUser?.role == UserRole.observateur;
  bool get isElecteur =>
      _currentUser?.role == UserRole.electeur ||
      _currentUser?.role == UserRole.diaspora;
  bool get isDiaspora =>
      _currentUser?.estDiaspora == true ||
      _currentUser?.role == UserRole.diaspora;

  // ─── Initialisation ─────────────────────────────────────────────────────────
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance().timeout(const Duration(seconds: 3), onTimeout: () => throw Exception('prefs timeout'));
      final savedUserId = prefs.getString('user_id');

      _elections = DemoData.elections;
      _notifications = DemoData.notifications;
      _bureaux = DemoData.bureaux;
      _blockchain = DemoData.blockchain;
      _incidents = DemoData.incidents;
      _lessons = DemoData.lessons;
      _impactMetrics = DemoData.impactMetrics;
      _partenaires = DemoData.partenaires;
      _pointsDiaspora = DemoData.pointsDiaspora;
      _auditLogs = DemoData.auditLogs;

      final votees = prefs.getStringList('elections_votees') ?? [];
      _electionsVotees = votees.toSet();

      final completed = prefs.getStringList('lessons_completed') ?? [];
      _lessonsCompleted.addAll(completed);
      _civicPoints = prefs.getInt('civic_points') ?? 0;

      if (savedUserId != null) {
        final user = DemoData.allUsers.where((u) => u.id == savedUserId);
        if (user.isNotEmpty) {
          _currentUser = user.first;
          _isAuthenticated = true;
        }
      }
    } catch (e) {
      _error = 'Erreur d\'initialisation: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  // ─── Authentification ───────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    try {
      final users = {
        'admin@vote.bi': {'password': 'admin123', 'user': DemoData.admin},
        'jc.niyonkuru@email.bi': {
          'password': 'electeur123',
          'user': DemoData.electeurDemo
        },
        'marie.hakizimana@email.bi': {
          'password': 'electeur123',
          'user': DemoData.electeur2
        },
        'obs@ceni.bi': {'password': 'obs123', 'user': DemoData.observateur},
        'alice.nk@diaspora.bi': {
          'password': 'diaspora123',
          'user': DemoData.diasporaUser
        },
      };

      if (users.containsKey(email.toLowerCase()) &&
          users[email.toLowerCase()]!['password'] == password) {
        _currentUser = users[email.toLowerCase()]!['user'] as User;
        _isAuthenticated = true;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_id', _currentUser!.id);

        _addAudit('CONNEXION', _currentUser!.email, 'Connexion réussie');

        _isLoading = false;
        notifyListeners();
        return true;
      }

      final byNce = DemoData.allUsers.where(
          (u) => u.numeroCarteElecteur.toLowerCase() == email.toLowerCase());
      if (byNce.isNotEmpty && password.length >= 4) {
        _currentUser = byNce.first;
        _isAuthenticated = true;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_id', _currentUser!.id);
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = 'Email ou mot de passe incorrect';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Erreur de connexion: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String nom,
    required String prenom,
    required String email,
    required String telephone,
    required String numeroCarteElecteur,
    required String province,
    required String commune,
    required String colline,
    required DateTime dateNaissance,
    required String password,
    String? postNom,
    Genre genre = Genre.masculin,
    String? lieuNaissance,
    String? profession,
    bool estDiaspora = false,
    String? paysResidence,
    String? villeResidence,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1000));

    try {
      final age = DateTime.now().year - dateNaissance.year;
      if (age < 18) {
        _error = 'Vous devez avoir au moins 18 ans pour vous inscrire';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (DemoData.allUsers.any((u) => u.email == email)) {
        _error = 'Cet email est déjà utilisé';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final now = DateTime.now();
      final newUser = User(
        nom: nom,
        prenom: prenom,
        postNom: postNom,
        email: email,
        telephone: telephone,
        numeroCarteElecteur: numeroCarteElecteur,
        province: province,
        commune: commune,
        colline: colline,
        dateNaissance: dateNaissance,
        lieuNaissance: lieuNaissance ?? province,
        genre: genre,
        profession: profession,
        estVerifie: true,
        otpVerifie: true,
        role: estDiaspora ? UserRole.diaspora : UserRole.electeur,
        estDiaspora: estDiaspora,
        paysResidence: paysResidence,
        villeResidence: villeResidence,
        dateEmissionCarte: now,
        dateExpirationCarte: DateTime(now.year + 10, now.month, now.day),
        scoreConfiance: estDiaspora ? 70 : 80,
        codeBureau: 'BV-${province.substring(0, 3).toUpperCase()}-NEW',
      );

      _currentUser = newUser;
      _isAuthenticated = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', newUser.id);

      _notifications.insert(
        0,
        AppNotification(
          titre: 'Bienvenue $prenom !',
          message:
              'Votre carte d\'électeur ${newUser.numeroCarteElecteur} a été créée. '
              'Complétez la biométrie pour un score de confiance maximal.',
          type: 'succes',
        ),
      );

      _addAudit('INSCRIPTION', email, 'Nouvel électeur inscrit: $nom $prenom');

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erreur d\'inscription: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    if (_currentUser != null) {
      _addAudit('DECONNEXION', _currentUser!.email, 'Déconnexion');
    }
    _currentUser = null;
    _isAuthenticated = false;
    _electionsVotees = {};
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('elections_votees');
    notifyListeners();
  }

  // ─── Vote ───────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> voter({
    required String electionId,
    required String candidatId,
  }) async {
    if (_currentUser == null) {
      return {'success': false, 'message': 'Vous devez être connecté'};
    }

    if (!_currentUser!.estEligible) {
      return {
        'success': false,
        'message': 'Vous n\'êtes pas éligible pour voter'
      };
    }

    if (_electionsVotees.contains(electionId)) {
      return {
        'success': false,
        'message': 'Vous avez déjà voté pour cette élection'
      };
    }

    final electionIndex = _elections.indexWhere((e) => e.id == electionId);
    if (electionIndex == -1) {
      return {'success': false, 'message': 'Élection introuvable'};
    }

    final election = _elections[electionIndex];
    if (election.status != ElectionStatus.enCours) {
      return {
        'success': false,
        'message': 'Cette élection n\'est pas ouverte au vote'
      };
    }

    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1200));

    try {
      final uuid = const Uuid();
      final blockHash = uuid.v4().replaceAll('-', '').substring(0, 32);
      final vote = Vote(
        electionId: electionId,
        candidatId: candidatId,
        electeurId: _currentUser!.id,
        bureauVote: _currentUser!.estDiaspora
            ? (_currentUser!.bureauVoteAssigne ??
                '${_currentUser!.villeResidence}, ${_currentUser!.paysResidence}')
            : (_currentUser!.bureauVoteAssigne ??
                '${_currentUser!.commune}, ${_currentUser!.province}'),
        viaDiaspora: _currentUser!.estDiaspora,
        viaBiometrie: _currentUser!.biometrieEnrolee,
        blockHash: blockHash,
        blockNumber: _blockCounter,
        deviceId: 'DEV-${uuid.v4().substring(0, 8).toUpperCase()}',
      );
      _votes.add(vote);

      final candidats = List<Candidat>.from(election.candidats);
      final candIndex = candidats.indexWhere((c) => c.id == candidatId);
      if (candIndex != -1) {
        candidats[candIndex] =
            candidats[candIndex].copyWith(votes: candidats[candIndex].votes + 1);
      }

      _elections[electionIndex] = election.copyWith(
        candidats: candidats,
        totalVotes: election.totalVotes + 1,
        votesDiaspora: election.votesDiaspora +
            (_currentUser!.estDiaspora ? 1 : 0),
        votesBiometriques: election.votesBiometriques +
            (_currentUser!.biometrieEnrolee ? 1 : 0),
      );

      _electionsVotees.add(electionId);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('elections_votees', _electionsVotees.toList());

      // Ancrer un mini-bloc
      final prevHash =
          _blockchain.isNotEmpty ? _blockchain.last.hash : '0' * 32;
      _blockchain = [
        ..._blockchain,
        BlockchainBlock(
          index: _blockCounter,
          hash: blockHash,
          previousHash: prevHash,
          timestamp: DateTime.now(),
          electionId: electionId,
          votesCount: _elections[electionIndex].totalVotes,
          merkleRoot: 'm${_blockCounter}_$blockHash',
        ),
      ];
      _blockCounter++;

      _notifications.insert(
        0,
        AppNotification(
          titre: 'Vote enregistré !',
          message:
              'Votre vote pour "${election.titre}" a été ancré dans la blockchain. '
              'Référence: ${vote.hash}',
          type: 'succes',
        ),
      );

      _addAudit(
        'VOTE',
        _currentUser!.numeroCarteElecteur,
        'Vote enregistré hash=${vote.hash} election=$electionId',
        niveau: 'success',
      );

      _isLoading = false;
      notifyListeners();
      return {
        'success': true,
        'message': 'Vote enregistré avec succès',
        'hash': vote.hash,
        'blockHash': blockHash,
        'vote': vote,
      };
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // ─── Biométrie ──────────────────────────────────────────────────────────────
  void enrollerBiometrie() {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      biometrieEnrolee: true,
      scoreConfiance: (_currentUser!.scoreConfiance + 15).clamp(0, 100),
    );
    _notifications.insert(
      0,
      AppNotification(
        titre: 'Biométrie enrôlée',
        message:
            'Vos empreintes ont été enregistrées. Score de confiance: ${_currentUser!.scoreConfiance}/100',
        type: 'securite',
      ),
    );
    _addAudit('BIOMETRIE', _currentUser!.numeroCarteElecteur,
        'Enrôlement biométrique réussi',
        niveau: 'success');
    notifyListeners();
  }

  // ─── Diaspora ───────────────────────────────────────────────────────────────
  void setDiasporaStatus({required String pays, required String ville}) {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      estDiaspora: true,
      paysResidence: pays,
      villeResidence: ville,
      role: UserRole.diaspora,
      bureauVoteAssigne: 'Ambassade du Burundi — $ville',
      codeBureau: 'BV-DIA-${pays.substring(0, 2).toUpperCase()}-001',
    );
    _notifications.insert(
      0,
      AppNotification(
        titre: 'Statut diaspora activé',
        message:
            'Vous pouvez voter depuis $ville, $pays via l\'ambassade ou en ligne.',
        type: 'diaspora',
      ),
    );
    notifyListeners();
  }

  // ─── Incidents ──────────────────────────────────────────────────────────────
  void signaleIncident(Incident incident) {
    _incidents.insert(0, incident);
    _notifications.insert(
      0,
      AppNotification(
        titre: 'Signalement reçu',
        message: 'Votre signalement "${incident.titre}" est en cours de traitement.',
        type: 'alerte',
      ),
    );
    _addAudit('INCIDENT', incident.signalePar, incident.titre,
        niveau: 'warning');
    notifyListeners();
  }

  void updateIncidentStatus(String id, IncidentStatus status) {
    final i = _incidents.indexWhere((x) => x.id == id);
    if (i == -1) return;
    final old = _incidents[i];
    _incidents[i] = Incident(
      id: old.id,
      type: old.type,
      status: status,
      titre: old.titre,
      description: old.description,
      province: old.province,
      commune: old.commune,
      bureauVote: old.bureauVote,
      signalePar: old.signalePar,
      date: old.date,
      anonyme: old.anonyme,
      priorite: old.priorite,
    );
    notifyListeners();
  }

  // ─── Éducation civique ──────────────────────────────────────────────────────
  Future<void> completeLesson(String lessonId, int points) async {
    if (_lessonsCompleted.contains(lessonId)) return;
    _lessonsCompleted.add(lessonId);
    _civicPoints += points;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'lessons_completed', _lessonsCompleted.toList());
    await prefs.setInt('civic_points', _civicPoints);

    // Boost confiance
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        scoreConfiance: (_currentUser!.scoreConfiance + 2).clamp(0, 100),
      );
    }

    _notifications.insert(
      0,
      AppNotification(
        titre: 'Leçon terminée ! +$points pts',
        message: 'Total: $_civicPoints points d\'éducation civique.',
        type: 'succes',
      ),
    );
    notifyListeners();
  }

  // ─── Admin ──────────────────────────────────────────────────────────────────
  Future<bool> creerElection(Election election) async {
    if (!isAdmin) return false;
    _elections.insert(0, election);
    _notifications.insert(
      0,
      AppNotification(
        titre: 'Nouvelle élection créée',
        message: 'L\'élection "${election.titre}" a été créée.',
        type: 'election',
      ),
    );
    _addAudit('CREATION_ELECTION', _currentUser?.email ?? 'admin',
        election.titre,
        niveau: 'success');
    notifyListeners();
    return true;
  }

  Future<bool> modifierStatutElection(
      String electionId, ElectionStatus status) async {
    if (!isAdmin) return false;
    final index = _elections.indexWhere((e) => e.id == electionId);
    if (index == -1) return false;
    _elections[index] = _elections[index].copyWith(status: status);
    _addAudit('STATUT_ELECTION', _currentUser?.email ?? 'admin',
        '${_elections[index].titre} → ${status.label}');
    notifyListeners();
    return true;
  }

  Future<bool> ajouterCandidat(String electionId, Candidat candidat) async {
    if (!isAdmin) return false;
    final index = _elections.indexWhere((e) => e.id == electionId);
    if (index == -1) return false;
    final candidats = List<Candidat>.from(_elections[index].candidats)
      ..add(candidat);
    _elections[index] = _elections[index].copyWith(candidats: candidats);
    notifyListeners();
    return true;
  }

  // ─── Notifications ──────────────────────────────────────────────────────────
  void marquerNotificationLue(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(lue: true);
      notifyListeners();
    }
  }

  void marquerToutesLues() {
    _notifications =
        _notifications.map((n) => n.copyWith(lue: true)).toList();
    notifyListeners();
  }

  // ─── Profil ─────────────────────────────────────────────────────────────────
  Future<void> updateProfile({
    String? nom,
    String? prenom,
    String? telephone,
    String? province,
    String? commune,
    String? colline,
  }) async {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      nom: nom,
      prenom: prenom,
      telephone: telephone,
      province: province,
      commune: commune,
      colline: colline,
    );
    notifyListeners();
  }

  Election? getElection(String id) {
    try {
      return _elections.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _addAudit(String action, String acteur, String details,
      {String niveau = 'info'}) {
    _auditLogs.insert(
      0,
      AuditLog(
        action: action,
        acteur: acteur,
        details: details,
        niveau: niveau,
        hash: 'AUD-${const Uuid().v4().substring(0, 8).toUpperCase()}',
      ),
    );
  }
}
