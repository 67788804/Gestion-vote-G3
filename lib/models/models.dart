import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ─── Rôles utilisateurs ───────────────────────────────────────────────────────
enum UserRole { electeur, administrateur, observateur, diaspora }

// ─── Statut d'une élection ────────────────────────────────────────────────────
enum ElectionStatus { brouillon, programmee, enCours, terminee, annulee }

// ─── Type d'élection ──────────────────────────────────────────────────────────
enum ElectionType {
  presidentielle,
  legislative,
  communale,
  senatorial,
  referendum,
  autre,
}

extension ElectionTypeExt on ElectionType {
  String get label {
    switch (this) {
      case ElectionType.presidentielle:
        return 'Présidentielle';
      case ElectionType.legislative:
        return 'Législative';
      case ElectionType.communale:
        return 'Communale';
      case ElectionType.senatorial:
        return 'Sénatoriale';
      case ElectionType.referendum:
        return 'Référendum';
      case ElectionType.autre:
        return 'Autre';
    }
  }

  String get icon {
    switch (this) {
      case ElectionType.presidentielle:
        return '🏛️';
      case ElectionType.legislative:
        return '📜';
      case ElectionType.communale:
        return '🏘️';
      case ElectionType.senatorial:
        return '⚖️';
      case ElectionType.referendum:
        return '🗳️';
      case ElectionType.autre:
        return '📋';
    }
  }
}

extension ElectionStatusExt on ElectionStatus {
  String get label {
    switch (this) {
      case ElectionStatus.brouillon:
        return 'Brouillon';
      case ElectionStatus.programmee:
        return 'Programmée';
      case ElectionStatus.enCours:
        return 'En cours';
      case ElectionStatus.terminee:
        return 'Terminée';
      case ElectionStatus.annulee:
        return 'Annulée';
    }
  }
}

// ─── Genre ────────────────────────────────────────────────────────────────────
enum Genre { masculin, feminin }

extension GenreExt on Genre {
  String get label => this == Genre.masculin ? 'Masculin' : 'Féminin';
  String get code => this == Genre.masculin ? 'M' : 'F';
}

// ─── Utilisateur / Carte d'électeur complète ──────────────────────────────────
class User {
  final String id;
  final String nom;
  final String prenom;
  final String? postNom;
  final String email;
  final String telephone;
  final String numeroCarteElecteur; // NCE Burundi
  final String? numeroCNI; // Carte Nationale d'Identité
  final String? lieuNaissance;
  final Genre genre;
  final String province;
  final String commune;
  final String colline;
  final String? zone;
  final String? adresse;
  final String? profession;
  final UserRole role;
  final String? photoUrl;
  final DateTime dateNaissance;
  final DateTime? dateEmissionCarte;
  final DateTime? dateExpirationCarte;
  final String? bureauVoteAssigne;
  final String? codeBureau;
  final bool estVerifie;
  final bool biometrieEnrolee;
  final bool otpVerifie;
  final bool estDiaspora;
  final String? paysResidence; // pour diaspora
  final String? villeResidence;
  final int scoreConfiance; // 0-100 trust score
  final DateTime creeLe;
  final String? nationalite;
  final String? groupeSanguin;
  final String? nomPere;
  final String? nomMere;
  final String? qrCodeData;

  User({
    String? id,
    required this.nom,
    required this.prenom,
    this.postNom,
    required this.email,
    required this.telephone,
    required this.numeroCarteElecteur,
    this.numeroCNI,
    this.lieuNaissance,
    this.genre = Genre.masculin,
    required this.province,
    required this.commune,
    required this.colline,
    this.zone,
    this.adresse,
    this.profession,
    this.role = UserRole.electeur,
    this.photoUrl,
    required this.dateNaissance,
    this.dateEmissionCarte,
    this.dateExpirationCarte,
    this.bureauVoteAssigne,
    this.codeBureau,
    this.estVerifie = false,
    this.biometrieEnrolee = false,
    this.otpVerifie = false,
    this.estDiaspora = false,
    this.paysResidence,
    this.villeResidence,
    this.scoreConfiance = 50,
    DateTime? creeLe,
    this.nationalite = 'Burundaise',
    this.groupeSanguin,
    this.nomPere,
    this.nomMere,
    this.qrCodeData,
  })  : id = id ?? _uuid.v4(),
        creeLe = creeLe ?? DateTime.now();

  String get nomComplet {
    final parts = [prenom, if (postNom != null && postNom!.isNotEmpty) postNom, nom];
    return parts.where((p) => p != null && p.toString().isNotEmpty).join(' ');
  }

  String get nomOfficiel =>
      '${nom.toUpperCase()} $prenom${postNom != null ? ' $postNom' : ''}';

  String get initiales =>
      '${prenom.isNotEmpty ? prenom[0] : ''}${nom.isNotEmpty ? nom[0] : ''}'
          .toUpperCase();

  int get age {
    final now = DateTime.now();
    int a = now.year - dateNaissance.year;
    if (now.month < dateNaissance.month ||
        (now.month == dateNaissance.month && now.day < dateNaissance.day)) {
      a--;
    }
    return a;
  }

  bool get estEligible => age >= 18 && estVerifie;

  bool get carteValide {
    if (dateExpirationCarte == null) return estVerifie;
    return DateTime.now().isBefore(dateExpirationCarte!) && estVerifie;
  }

  String get niveauConfiance {
    if (scoreConfiance >= 90) return 'Excellent';
    if (scoreConfiance >= 75) return 'Élevé';
    if (scoreConfiance >= 50) return 'Moyen';
    if (scoreConfiance >= 25) return 'Faible';
    return 'Critique';
  }

  /// Génère le payload QR de la carte d'électeur
  String get carteQrPayload =>
      qrCodeData ??
      'CENI-BI|$numeroCarteElecteur|${nom.toUpperCase()}|$prenom|${dateNaissance.toIso8601String().substring(0, 10)}|$province|$commune|${codeBureau ?? "BV000"}';

  User copyWith({
    String? nom,
    String? prenom,
    String? postNom,
    String? email,
    String? telephone,
    String? province,
    String? commune,
    String? colline,
    String? zone,
    String? adresse,
    String? profession,
    UserRole? role,
    String? photoUrl,
    bool? estVerifie,
    bool? biometrieEnrolee,
    bool? otpVerifie,
    bool? estDiaspora,
    String? paysResidence,
    String? villeResidence,
    int? scoreConfiance,
    String? bureauVoteAssigne,
    String? codeBureau,
    String? numeroCNI,
    String? lieuNaissance,
    Genre? genre,
    DateTime? dateEmissionCarte,
    DateTime? dateExpirationCarte,
    String? nomPere,
    String? nomMere,
    String? groupeSanguin,
  }) {
    return User(
      id: id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      postNom: postNom ?? this.postNom,
      email: email ?? this.email,
      telephone: telephone ?? this.telephone,
      numeroCarteElecteur: numeroCarteElecteur,
      numeroCNI: numeroCNI ?? this.numeroCNI,
      lieuNaissance: lieuNaissance ?? this.lieuNaissance,
      genre: genre ?? this.genre,
      province: province ?? this.province,
      commune: commune ?? this.commune,
      colline: colline ?? this.colline,
      zone: zone ?? this.zone,
      adresse: adresse ?? this.adresse,
      profession: profession ?? this.profession,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      dateNaissance: dateNaissance,
      dateEmissionCarte: dateEmissionCarte ?? this.dateEmissionCarte,
      dateExpirationCarte: dateExpirationCarte ?? this.dateExpirationCarte,
      bureauVoteAssigne: bureauVoteAssigne ?? this.bureauVoteAssigne,
      codeBureau: codeBureau ?? this.codeBureau,
      estVerifie: estVerifie ?? this.estVerifie,
      biometrieEnrolee: biometrieEnrolee ?? this.biometrieEnrolee,
      otpVerifie: otpVerifie ?? this.otpVerifie,
      estDiaspora: estDiaspora ?? this.estDiaspora,
      paysResidence: paysResidence ?? this.paysResidence,
      villeResidence: villeResidence ?? this.villeResidence,
      scoreConfiance: scoreConfiance ?? this.scoreConfiance,
      creeLe: creeLe,
      nationalite: nationalite,
      groupeSanguin: groupeSanguin ?? this.groupeSanguin,
      nomPere: nomPere ?? this.nomPere,
      nomMere: nomMere ?? this.nomMere,
      qrCodeData: qrCodeData,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'prenom': prenom,
        'postNom': postNom,
        'email': email,
        'telephone': telephone,
        'numeroCarteElecteur': numeroCarteElecteur,
        'numeroCNI': numeroCNI,
        'lieuNaissance': lieuNaissance,
        'genre': genre.name,
        'province': province,
        'commune': commune,
        'colline': colline,
        'zone': zone,
        'adresse': adresse,
        'profession': profession,
        'role': role.name,
        'photoUrl': photoUrl,
        'dateNaissance': dateNaissance.toIso8601String(),
        'dateEmissionCarte': dateEmissionCarte?.toIso8601String(),
        'dateExpirationCarte': dateExpirationCarte?.toIso8601String(),
        'bureauVoteAssigne': bureauVoteAssigne,
        'codeBureau': codeBureau,
        'estVerifie': estVerifie,
        'biometrieEnrolee': biometrieEnrolee,
        'otpVerifie': otpVerifie,
        'estDiaspora': estDiaspora,
        'paysResidence': paysResidence,
        'villeResidence': villeResidence,
        'scoreConfiance': scoreConfiance,
        'creeLe': creeLe.toIso8601String(),
        'nationalite': nationalite,
        'groupeSanguin': groupeSanguin,
        'nomPere': nomPere,
        'nomMere': nomMere,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'],
        nom: json['nom'],
        prenom: json['prenom'],
        postNom: json['postNom'],
        email: json['email'],
        telephone: json['telephone'],
        numeroCarteElecteur: json['numeroCarteElecteur'],
        numeroCNI: json['numeroCNI'],
        lieuNaissance: json['lieuNaissance'],
        genre: Genre.values.firstWhere((g) => g.name == json['genre'],
            orElse: () => Genre.masculin),
        province: json['province'],
        commune: json['commune'],
        colline: json['colline'],
        zone: json['zone'],
        adresse: json['adresse'],
        profession: json['profession'],
        role: UserRole.values.firstWhere((r) => r.name == json['role'],
            orElse: () => UserRole.electeur),
        photoUrl: json['photoUrl'],
        dateNaissance: DateTime.parse(json['dateNaissance']),
        dateEmissionCarte: json['dateEmissionCarte'] != null
            ? DateTime.parse(json['dateEmissionCarte'])
            : null,
        dateExpirationCarte: json['dateExpirationCarte'] != null
            ? DateTime.parse(json['dateExpirationCarte'])
            : null,
        bureauVoteAssigne: json['bureauVoteAssigne'],
        codeBureau: json['codeBureau'],
        estVerifie: json['estVerifie'] ?? false,
        biometrieEnrolee: json['biometrieEnrolee'] ?? false,
        otpVerifie: json['otpVerifie'] ?? false,
        estDiaspora: json['estDiaspora'] ?? false,
        paysResidence: json['paysResidence'],
        villeResidence: json['villeResidence'],
        scoreConfiance: json['scoreConfiance'] ?? 50,
        creeLe: DateTime.parse(json['creeLe']),
        nationalite: json['nationalite'] ?? 'Burundaise',
        groupeSanguin: json['groupeSanguin'],
        nomPere: json['nomPere'],
        nomMere: json['nomMere'],
      );
}

// ─── Candidat ─────────────────────────────────────────────────────────────────
class Candidat {
  final String id;
  final String nom;
  final String prenom;
  final String? parti;
  final String? photoUrl;
  final String biographie;
  final String? slogan;
  final int numeroBulletin;
  final String? couleurParti;
  final int votes;
  final String electionId;
  final String? programme; // résumé du programme
  final List<String> propositions;

  Candidat({
    String? id,
    required this.nom,
    required this.prenom,
    this.parti,
    this.photoUrl,
    this.biographie = '',
    this.slogan,
    required this.numeroBulletin,
    this.couleurParti,
    this.votes = 0,
    required this.electionId,
    this.programme,
    List<String>? propositions,
  })  : id = id ?? _uuid.v4(),
        propositions = propositions ?? [];

  String get nomComplet => '$prenom $nom';
  String get initiales =>
      '${prenom.isNotEmpty ? prenom[0] : ''}${nom.isNotEmpty ? nom[0] : ''}'
          .toUpperCase();

  Candidat copyWith({int? votes, String? biographie, String? slogan}) {
    return Candidat(
      id: id,
      nom: nom,
      prenom: prenom,
      parti: parti,
      photoUrl: photoUrl,
      biographie: biographie ?? this.biographie,
      slogan: slogan ?? this.slogan,
      numeroBulletin: numeroBulletin,
      couleurParti: couleurParti,
      votes: votes ?? this.votes,
      electionId: electionId,
      programme: programme,
      propositions: propositions,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'prenom': prenom,
        'parti': parti,
        'photoUrl': photoUrl,
        'biographie': biographie,
        'slogan': slogan,
        'numeroBulletin': numeroBulletin,
        'couleurParti': couleurParti,
        'votes': votes,
        'electionId': electionId,
        'programme': programme,
        'propositions': propositions,
      };

  factory Candidat.fromJson(Map<String, dynamic> json) => Candidat(
        id: json['id'],
        nom: json['nom'],
        prenom: json['prenom'],
        parti: json['parti'],
        photoUrl: json['photoUrl'],
        biographie: json['biographie'] ?? '',
        slogan: json['slogan'],
        numeroBulletin: json['numeroBulletin'],
        couleurParti: json['couleurParti'],
        votes: json['votes'] ?? 0,
        electionId: json['electionId'],
        programme: json['programme'],
        propositions:
            (json['propositions'] as List?)?.map((e) => e.toString()).toList(),
      );
}

// ─── Élection ─────────────────────────────────────────────────────────────────
class Election {
  final String id;
  final String titre;
  final String description;
  final ElectionType type;
  final ElectionStatus status;
  final DateTime dateDebut;
  final DateTime dateFin;
  final List<Candidat> candidats;
  final int totalVotes;
  final int totalElecteursInscrits;
  final String? province;
  final String? commune;
  final bool resultatsPublics;
  final DateTime creeLe;
  final String creePar;
  final bool accepteDiaspora;
  final bool biometrieRequise;
  final int votesDiaspora;
  final int votesBiometriques;
  final String? blockchainRoot; // Merkle root simulé

  Election({
    String? id,
    required this.titre,
    this.description = '',
    required this.type,
    this.status = ElectionStatus.brouillon,
    required this.dateDebut,
    required this.dateFin,
    List<Candidat>? candidats,
    this.totalVotes = 0,
    this.totalElecteursInscrits = 0,
    this.province,
    this.commune,
    this.resultatsPublics = false,
    DateTime? creeLe,
    this.creePar = '',
    this.accepteDiaspora = true,
    this.biometrieRequise = false,
    this.votesDiaspora = 0,
    this.votesBiometriques = 0,
    this.blockchainRoot,
  })  : id = id ?? _uuid.v4(),
        candidats = candidats ?? [],
        creeLe = creeLe ?? DateTime.now();

  bool get estActive {
    final now = DateTime.now();
    return status == ElectionStatus.enCours &&
        now.isAfter(dateDebut) &&
        now.isBefore(dateFin);
  }

  bool get estTerminee =>
      status == ElectionStatus.terminee || DateTime.now().isAfter(dateFin);

  double get tauxParticipation {
    if (totalElecteursInscrits == 0) return 0;
    return (totalVotes / totalElecteursInscrits) * 100;
  }

  Candidat? get vainqueur {
    if (candidats.isEmpty) return null;
    final sorted = List<Candidat>.from(candidats)
      ..sort((a, b) => b.votes.compareTo(a.votes));
    return sorted.first;
  }

  Duration get tempsRestant {
    final now = DateTime.now();
    if (now.isAfter(dateFin)) return Duration.zero;
    return dateFin.difference(now);
  }

  Election copyWith({
    String? titre,
    String? description,
    ElectionStatus? status,
    DateTime? dateDebut,
    DateTime? dateFin,
    List<Candidat>? candidats,
    int? totalVotes,
    int? totalElecteursInscrits,
    bool? resultatsPublics,
    int? votesDiaspora,
    int? votesBiometriques,
    String? blockchainRoot,
  }) {
    return Election(
      id: id,
      titre: titre ?? this.titre,
      description: description ?? this.description,
      type: type,
      status: status ?? this.status,
      dateDebut: dateDebut ?? this.dateDebut,
      dateFin: dateFin ?? this.dateFin,
      candidats: candidats ?? this.candidats,
      totalVotes: totalVotes ?? this.totalVotes,
      totalElecteursInscrits:
          totalElecteursInscrits ?? this.totalElecteursInscrits,
      province: province,
      commune: commune,
      resultatsPublics: resultatsPublics ?? this.resultatsPublics,
      creeLe: creeLe,
      creePar: creePar,
      accepteDiaspora: accepteDiaspora,
      biometrieRequise: biometrieRequise,
      votesDiaspora: votesDiaspora ?? this.votesDiaspora,
      votesBiometriques: votesBiometriques ?? this.votesBiometriques,
      blockchainRoot: blockchainRoot ?? this.blockchainRoot,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titre': titre,
        'description': description,
        'type': type.name,
        'status': status.name,
        'dateDebut': dateDebut.toIso8601String(),
        'dateFin': dateFin.toIso8601String(),
        'candidats': candidats.map((c) => c.toJson()).toList(),
        'totalVotes': totalVotes,
        'totalElecteursInscrits': totalElecteursInscrits,
        'province': province,
        'commune': commune,
        'resultatsPublics': resultatsPublics,
        'creeLe': creeLe.toIso8601String(),
        'creePar': creePar,
        'accepteDiaspora': accepteDiaspora,
        'biometrieRequise': biometrieRequise,
        'votesDiaspora': votesDiaspora,
        'votesBiometriques': votesBiometriques,
        'blockchainRoot': blockchainRoot,
      };

  factory Election.fromJson(Map<String, dynamic> json) => Election(
        id: json['id'],
        titre: json['titre'],
        description: json['description'] ?? '',
        type: ElectionType.values.firstWhere((t) => t.name == json['type'],
            orElse: () => ElectionType.autre),
        status: ElectionStatus.values.firstWhere(
            (s) => s.name == json['status'],
            orElse: () => ElectionStatus.brouillon),
        dateDebut: DateTime.parse(json['dateDebut']),
        dateFin: DateTime.parse(json['dateFin']),
        candidats: (json['candidats'] as List?)
                ?.map((c) => Candidat.fromJson(c))
                .toList() ??
            [],
        totalVotes: json['totalVotes'] ?? 0,
        totalElecteursInscrits: json['totalElecteursInscrits'] ?? 0,
        province: json['province'],
        commune: json['commune'],
        resultatsPublics: json['resultatsPublics'] ?? false,
        creeLe: DateTime.parse(json['creeLe']),
        creePar: json['creePar'] ?? '',
        accepteDiaspora: json['accepteDiaspora'] ?? true,
        biometrieRequise: json['biometrieRequise'] ?? false,
        votesDiaspora: json['votesDiaspora'] ?? 0,
        votesBiometriques: json['votesBiometriques'] ?? 0,
        blockchainRoot: json['blockchainRoot'],
      );
}

// ─── Vote ─────────────────────────────────────────────────────────────────────
class Vote {
  final String id;
  final String electionId;
  final String candidatId;
  final String electeurId;
  final DateTime horodatage;
  final String? bureauVote;
  final String hash;
  final bool estValide;
  final bool viaDiaspora;
  final bool viaBiometrie;
  final String? blockHash; // hash blockchain simulé
  final int? blockNumber;
  final String? deviceId;
  final String? ipHash;

  Vote({
    String? id,
    required this.electionId,
    required this.candidatId,
    required this.electeurId,
    DateTime? horodatage,
    this.bureauVote,
    String? hash,
    this.estValide = true,
    this.viaDiaspora = false,
    this.viaBiometrie = false,
    this.blockHash,
    this.blockNumber,
    this.deviceId,
    this.ipHash,
  })  : id = id ?? _uuid.v4(),
        horodatage = horodatage ?? DateTime.now(),
        hash = hash ??
            _uuid.v4().replaceAll('-', '').substring(0, 16).toUpperCase();

  Map<String, dynamic> toJson() => {
        'id': id,
        'electionId': electionId,
        'candidatId': candidatId,
        'electeurId': electeurId,
        'horodatage': horodatage.toIso8601String(),
        'bureauVote': bureauVote,
        'hash': hash,
        'estValide': estValide,
        'viaDiaspora': viaDiaspora,
        'viaBiometrie': viaBiometrie,
        'blockHash': blockHash,
        'blockNumber': blockNumber,
        'deviceId': deviceId,
        'ipHash': ipHash,
      };

  factory Vote.fromJson(Map<String, dynamic> json) => Vote(
        id: json['id'],
        electionId: json['electionId'],
        candidatId: json['candidatId'],
        electeurId: json['electeurId'],
        horodatage: DateTime.parse(json['horodatage']),
        bureauVote: json['bureauVote'],
        hash: json['hash'],
        estValide: json['estValide'] ?? true,
        viaDiaspora: json['viaDiaspora'] ?? false,
        viaBiometrie: json['viaBiometrie'] ?? false,
        blockHash: json['blockHash'],
        blockNumber: json['blockNumber'],
        deviceId: json['deviceId'],
        ipHash: json['ipHash'],
      );
}

// ─── Notification ─────────────────────────────────────────────────────────────
class AppNotification {
  final String id;
  final String titre;
  final String message;
  final DateTime date;
  final bool lue;
  final String type; // info, alerte, succes, election, securite, diaspora

  AppNotification({
    String? id,
    required this.titre,
    required this.message,
    DateTime? date,
    this.lue = false,
    this.type = 'info',
  })  : id = id ?? _uuid.v4(),
        date = date ?? DateTime.now();

  AppNotification copyWith({bool? lue}) => AppNotification(
        id: id,
        titre: titre,
        message: message,
        date: date,
        lue: lue ?? this.lue,
        type: type,
      );
}

// ─── Bureau de vote ───────────────────────────────────────────────────────────
class BureauVote {
  final String id;
  final String nom;
  final String code; // ex: BV-GTE-001
  final String province;
  final String commune;
  final String colline;
  final String adresse;
  final int capacite;
  final int electeursInscrits;
  final int votesEnregistres;
  final double? latitude;
  final double? longitude;
  final bool estOuvert;
  final bool aConnexion;
  final bool aBiometrie;
  final String? responsable;
  final String? telephone;

  BureauVote({
    String? id,
    required this.nom,
    this.code = '',
    required this.province,
    required this.commune,
    required this.colline,
    this.adresse = '',
    this.capacite = 500,
    this.electeursInscrits = 0,
    this.votesEnregistres = 0,
    this.latitude,
    this.longitude,
    this.estOuvert = true,
    this.aConnexion = true,
    this.aBiometrie = false,
    this.responsable,
    this.telephone,
  }) : id = id ?? _uuid.v4();

  double get tauxOccupation =>
      capacite == 0 ? 0 : electeursInscrits / capacite;
}

// ─── Bloc blockchain (audit trail) ────────────────────────────────────────────
class BlockchainBlock {
  final int index;
  final String hash;
  final String previousHash;
  final DateTime timestamp;
  final String electionId;
  final int votesCount;
  final String merkleRoot;
  final bool valide;

  BlockchainBlock({
    required this.index,
    required this.hash,
    required this.previousHash,
    required this.timestamp,
    required this.electionId,
    required this.votesCount,
    required this.merkleRoot,
    this.valide = true,
  });
}

// ─── Incident / Signalement ───────────────────────────────────────────────────
enum IncidentType {
  irregularite,
  intimidation,
  fraude,
  technique,
  accessibilite,
  autre,
}

enum IncidentStatus { ouvert, enCours, resolu, rejete }

extension IncidentTypeExt on IncidentType {
  String get label {
    switch (this) {
      case IncidentType.irregularite:
        return 'Irrégularité';
      case IncidentType.intimidation:
        return 'Intimidation';
      case IncidentType.fraude:
        return 'Fraude suspectée';
      case IncidentType.technique:
        return 'Problème technique';
      case IncidentType.accessibilite:
        return 'Accessibilité';
      case IncidentType.autre:
        return 'Autre';
    }
  }

  String get icon {
    switch (this) {
      case IncidentType.irregularite:
        return '⚠️';
      case IncidentType.intimidation:
        return '🚫';
      case IncidentType.fraude:
        return '🔍';
      case IncidentType.technique:
        return '🔧';
      case IncidentType.accessibilite:
        return '♿';
      case IncidentType.autre:
        return '📋';
    }
  }
}

class Incident {
  final String id;
  final IncidentType type;
  final IncidentStatus status;
  final String titre;
  final String description;
  final String? province;
  final String? commune;
  final String? bureauVote;
  final String signalePar;
  final DateTime date;
  final bool anonyme;
  final int priorite; // 1-5

  Incident({
    String? id,
    required this.type,
    this.status = IncidentStatus.ouvert,
    required this.titre,
    required this.description,
    this.province,
    this.commune,
    this.bureauVote,
    required this.signalePar,
    DateTime? date,
    this.anonyme = false,
    this.priorite = 3,
  })  : id = id ?? _uuid.v4(),
        date = date ?? DateTime.now();
}

// ─── Module éducation civique ─────────────────────────────────────────────────
class CivicLesson {
  final String id;
  final String titre;
  final String categorie;
  final String contenu;
  final String icon;
  final int dureeMinutes;
  final int points;
  final List<CivicQuizQuestion> quiz;

  CivicLesson({
    String? id,
    required this.titre,
    required this.categorie,
    required this.contenu,
    this.icon = '📚',
    this.dureeMinutes = 5,
    this.points = 10,
    List<CivicQuizQuestion>? quiz,
  })  : id = id ?? _uuid.v4(),
        quiz = quiz ?? [];
}

class CivicQuizQuestion {
  final String question;
  final List<String> options;
  final int bonneReponse;

  CivicQuizQuestion({
    required this.question,
    required this.options,
    required this.bonneReponse,
  });
}

// ─── Métriques investisseurs / impact ────────────────────────────────────────
class ImpactMetric {
  final String id;
  final String titre;
  final String valeur;
  final String unite;
  final String description;
  final double? evolution; // % vs période précédente
  final String icon;
  final String categorie; // gouvernance, tech, social, economique

  ImpactMetric({
    String? id,
    required this.titre,
    required this.valeur,
    this.unite = '',
    this.description = '',
    this.evolution,
    this.icon = '📊',
    this.categorie = 'gouvernance',
  }) : id = id ?? _uuid.v4();
}

// ─── Partenaire / Investisseur ────────────────────────────────────────────────
class Partenaire {
  final String id;
  final String nom;
  final String type; // bailleur, tech, ong, gouvernement, diaspora
  final String pays;
  final String description;
  final String? logo;
  final bool actif;

  Partenaire({
    String? id,
    required this.nom,
    required this.type,
    required this.pays,
    this.description = '',
    this.logo,
    this.actif = true,
  }) : id = id ?? _uuid.v4();
}

// ─── Ambassade / Consulat (vote diaspora) ─────────────────────────────────────
class PointDiaspora {
  final String id;
  final String nom;
  final String pays;
  final String ville;
  final String type; // ambassade, consulat, centre_vote
  final int electeursInscrits;
  final int votesEnregistres;
  final String? adresse;
  final String? telephone;
  final bool estOuvert;

  PointDiaspora({
    String? id,
    required this.nom,
    required this.pays,
    required this.ville,
    this.type = 'ambassade',
    this.electeursInscrits = 0,
    this.votesEnregistres = 0,
    this.adresse,
    this.telephone,
    this.estOuvert = true,
  }) : id = id ?? _uuid.v4();
}

// ─── Journal d'audit ──────────────────────────────────────────────────────────
class AuditLog {
  final String id;
  final String action;
  final String acteur;
  final String details;
  final DateTime timestamp;
  final String? hash;
  final String niveau; // info, warning, critical, success

  AuditLog({
    String? id,
    required this.action,
    required this.acteur,
    required this.details,
    DateTime? timestamp,
    this.hash,
    this.niveau = 'info',
  })  : id = id ?? _uuid.v4(),
        timestamp = timestamp ?? DateTime.now();
}
