import '../models/models.dart';

/// Données de démonstration réalistes pour le Burundi — niveau investissement
class DemoData {
  static final User admin = User(
    id: 'admin-001',
    nom: 'Ndayishimiye',
    prenom: 'Admin',
    postNom: 'CENI',
    email: 'admin@vote.bi',
    telephone: '+257 79 000 001',
    numeroCarteElecteur: 'NCE-2018-000001',
    numeroCNI: 'CNI-BI-1985-0315-001',
    lieuNaissance: 'Gitega',
    genre: Genre.masculin,
    province: 'Gitega',
    commune: 'Gitega',
    colline: 'Centre-ville',
    zone: 'Zone urbaine',
    adresse: 'Avenue de l\'Unité, Gitega',
    profession: 'Administrateur électoral',
    role: UserRole.administrateur,
    dateNaissance: DateTime(1985, 3, 15),
    dateEmissionCarte: DateTime(2018, 6, 1),
    dateExpirationCarte: DateTime(2028, 6, 1),
    bureauVoteAssigne: 'École Primaire de Gitega Centre',
    codeBureau: 'BV-GTE-001',
    estVerifie: true,
    biometrieEnrolee: true,
    otpVerifie: true,
    scoreConfiance: 98,
    nomPere: 'Ndayishimiye Pierre',
    nomMere: 'Niyonzima Claire',
    groupeSanguin: 'O+',
  );

  static final User electeurDemo = User(
    id: 'electeur-001',
    nom: 'Niyonkuru',
    prenom: 'Jean-Claude',
    postNom: 'Irakoze',
    email: 'jc.niyonkuru@email.bi',
    telephone: '+257 79 123 456',
    numeroCarteElecteur: 'NCE-2020-784512',
    numeroCNI: 'CNI-BI-1990-0722-784',
    lieuNaissance: 'Gitega',
    genre: Genre.masculin,
    province: 'Gitega',
    commune: 'Gitega',
    colline: 'Nyabihanga',
    zone: 'Zone rurale',
    adresse: 'Colline Nyabihanga, près du marché',
    profession: 'Enseignant',
    role: UserRole.electeur,
    dateNaissance: DateTime(1990, 7, 22),
    dateEmissionCarte: DateTime(2020, 3, 15),
    dateExpirationCarte: DateTime(2030, 3, 15),
    bureauVoteAssigne: 'Lycée de Gitega',
    codeBureau: 'BV-GTE-002',
    estVerifie: true,
    biometrieEnrolee: true,
    otpVerifie: true,
    scoreConfiance: 92,
    nomPere: 'Niyonkuru Emile',
    nomMere: 'Hakizimana Josephine',
    groupeSanguin: 'A+',
  );

  static final User electeur2 = User(
    id: 'electeur-002',
    nom: 'Hakizimana',
    prenom: 'Marie',
    postNom: 'Chantal',
    email: 'marie.hakizimana@email.bi',
    telephone: '+257 71 987 654',
    numeroCarteElecteur: 'NCE-2020-456789',
    numeroCNI: 'CNI-BI-1988-1105-456',
    lieuNaissance: 'Bujumbura',
    genre: Genre.feminin,
    province: 'Bujumbura Mairie',
    commune: 'Mukaza',
    colline: 'Rohero',
    zone: 'Zone urbaine',
    adresse: 'Avenue du Large, Rohero I',
    profession: 'Commerçante',
    role: UserRole.electeur,
    dateNaissance: DateTime(1988, 11, 5),
    dateEmissionCarte: DateTime(2020, 5, 20),
    dateExpirationCarte: DateTime(2030, 5, 20),
    bureauVoteAssigne: 'École Communautaire Rohero',
    codeBureau: 'BV-BJM-001',
    estVerifie: true,
    biometrieEnrolee: false,
    otpVerifie: true,
    scoreConfiance: 78,
    nomPere: 'Hakizimana Jean',
    nomMere: 'Ndayizeye Immaculée',
    groupeSanguin: 'B+',
  );

  static final User observateur = User(
    id: 'obs-001',
    nom: 'Barakamfitiye',
    prenom: 'Pierre',
    email: 'obs@ceni.bi',
    telephone: '+257 75 111 222',
    numeroCarteElecteur: 'NCE-2019-OBS001',
    numeroCNI: 'CNI-BI-1975-0110-OBS',
    lieuNaissance: 'Ngozi',
    genre: Genre.masculin,
    province: 'Bujumbura Mairie',
    commune: 'Ntahangwa',
    colline: 'Ngagara',
    profession: 'Observateur électoral',
    role: UserRole.observateur,
    dateNaissance: DateTime(1975, 1, 10),
    dateEmissionCarte: DateTime(2019, 1, 10),
    dateExpirationCarte: DateTime(2029, 1, 10),
    bureauVoteAssigne: 'Centre Culturel Ngagara',
    codeBureau: 'BV-BJM-002',
    estVerifie: true,
    biometrieEnrolee: true,
    otpVerifie: true,
    scoreConfiance: 95,
  );

  static final User diasporaUser = User(
    id: 'diaspora-001',
    nom: 'Nkurunziza',
    prenom: 'Alice',
    postNom: 'Uwimana',
    email: 'alice.nk@diaspora.bi',
    telephone: '+32 470 12 34 56',
    numeroCarteElecteur: 'NCE-2021-DIA001',
    numeroCNI: 'CNI-BI-1992-0408-DIA',
    lieuNaissance: 'Bujumbura',
    genre: Genre.feminin,
    province: 'Bujumbura Mairie',
    commune: 'Mukaza',
    colline: 'Rohero',
    profession: 'Ingénieure logicielle',
    role: UserRole.diaspora,
    dateNaissance: DateTime(1992, 4, 8),
    dateEmissionCarte: DateTime(2021, 8, 1),
    dateExpirationCarte: DateTime(2031, 8, 1),
    bureauVoteAssigne: 'Ambassade du Burundi — Bruxelles',
    codeBureau: 'BV-DIA-BE-001',
    estVerifie: true,
    biometrieEnrolee: true,
    otpVerifie: true,
    estDiaspora: true,
    paysResidence: 'Belgique',
    villeResidence: 'Bruxelles',
    scoreConfiance: 88,
    nomPere: 'Nkurunziza Paul',
    nomMere: 'Niyonsaba Grace',
    groupeSanguin: 'O-',
  );

  static List<User> get allUsers =>
      [admin, electeurDemo, electeur2, observateur, diasporaUser];

  static List<Election> get elections {
    final now = DateTime.now();
    return [
      Election(
        id: 'elec-001',
        titre: 'Élection Présidentielle 2026',
        description:
            'Élection du Président de la République du Burundi pour un mandat de 7 ans. '
            'Votez pour le candidat de votre choix. Un seul vote par électeur. '
            'Vote diaspora et biométrie activés.',
        type: ElectionType.presidentielle,
        status: ElectionStatus.enCours,
        dateDebut: now.subtract(const Duration(days: 1)),
        dateFin: now.add(const Duration(days: 2)),
        totalElecteursInscrits: 4850000,
        totalVotes: 1245780,
        resultatsPublics: true,
        creePar: admin.id,
        accepteDiaspora: true,
        biometrieRequise: false,
        votesDiaspora: 42350,
        votesBiometriques: 890120,
        blockchainRoot: 'a3f8c2e91b7d4e6f0a1c5b8d2e4f7a9c',
        candidats: [
          Candidat(
            id: 'cand-001',
            nom: 'Ndayishimiye',
            prenom: 'Évariste',
            parti: 'CNDD-FDD',
            biographie:
                'Président sortant du Burundi. Ancien général de l\'armée, '
                'engagé pour la paix et le développement économique du pays.',
            slogan: 'Ensemble pour un Burundi prospère',
            numeroBulletin: 1,
            couleurParti: '#1EB53A',
            votes: 672340,
            electionId: 'elec-001',
            programme: 'Croissance économique, infrastructures, santé universelle',
            propositions: [
              'Créer 500 000 emplois d\'ici 2030',
              'Électrifier 80% du territoire',
              'Gratuité des soins pour les moins de 5 ans',
              'Moderniser l\'agriculture',
            ],
          ),
          Candidat(
            id: 'cand-002',
            nom: 'Rwasa',
            prenom: 'Agathon',
            parti: 'CNL',
            biographie:
                'Leader de l\'opposition, défenseur des droits démocratiques '
                'et de la justice sociale au Burundi.',
            slogan: 'Un nouveau départ pour le Burundi',
            numeroBulletin: 2,
            couleurParti: '#CE1126',
            votes: 389120,
            electionId: 'elec-001',
            programme: 'Démocratie, justice, réconciliation nationale',
            propositions: [
              'Réforme du système judiciaire',
              'Liberté de la presse garantie',
              'Dialogue national inclusif',
              'Lutte anti-corruption renforcée',
            ],
          ),
          Candidat(
            id: 'cand-003',
            nom: 'Nditije',
            prenom: 'Charles',
            parti: 'UPRONA',
            biographie:
                'Homme politique expérimenté, ancien président de l\'Assemblée nationale. '
                'Milite pour l\'unité nationale.',
            slogan: 'Unité, Travail, Progrès',
            numeroBulletin: 3,
            couleurParti: '#FFD700',
            votes: 124560,
            electionId: 'elec-001',
            programme: 'Unité nationale et développement rural',
            propositions: [
              'Soutien massif aux agriculteurs',
              'Routes rurales bitumées',
              'Éducation technique gratuite',
            ],
          ),
          Candidat(
            id: 'cand-004',
            nom: 'Nduwimana',
            prenom: 'Pascasie',
            parti: 'Indépendant',
            biographie:
                'Entrepreneure sociale et activiste pour les droits des femmes. '
                'Première candidate indépendante à la présidentielle.',
            slogan: 'La voix de tous les Burundais',
            numeroBulletin: 4,
            couleurParti: '#6B7280',
            votes: 59760,
            electionId: 'elec-001',
            programme: 'Égalité femmes-hommes, entrepreneuriat jeune',
            propositions: [
              'Quota 50% femmes dans l\'administration',
              'Fonds d\'entrepreneuriat jeunesse',
              'Protection de l\'environnement',
            ],
          ),
        ],
      ),
      Election(
        id: 'elec-002',
        titre: 'Élections Législatives 2026',
        description:
            'Élection des députés à l\'Assemblée Nationale du Burundi. '
            '100 sièges à pourvoir pour un mandat de 5 ans.',
        type: ElectionType.legislative,
        status: ElectionStatus.programmee,
        dateDebut: now.add(const Duration(days: 45)),
        dateFin: now.add(const Duration(days: 46)),
        totalElecteursInscrits: 4850000,
        totalVotes: 0,
        resultatsPublics: false,
        creePar: admin.id,
        accepteDiaspora: true,
        candidats: [
          Candidat(
            id: 'cand-101',
            nom: 'Liste CNDD-FDD',
            prenom: '',
            parti: 'CNDD-FDD',
            biographie: 'Liste nationale du parti CNDD-FDD pour les législatives.',
            numeroBulletin: 1,
            couleurParti: '#1EB53A',
            electionId: 'elec-002',
          ),
          Candidat(
            id: 'cand-102',
            nom: 'Liste CNL',
            prenom: '',
            parti: 'CNL',
            biographie: 'Liste nationale du parti CNL pour les législatives.',
            numeroBulletin: 2,
            couleurParti: '#CE1126',
            electionId: 'elec-002',
          ),
          Candidat(
            id: 'cand-103',
            nom: 'Liste UPRONA',
            prenom: '',
            parti: 'UPRONA',
            biographie: 'Liste nationale du parti UPRONA pour les législatives.',
            numeroBulletin: 3,
            couleurParti: '#FFD700',
            electionId: 'elec-002',
          ),
        ],
      ),
      Election(
        id: 'elec-003',
        titre: 'Élection Communale - Gitega',
        description:
            'Élection du conseil communal de Gitega, capitale politique du Burundi.',
        type: ElectionType.communale,
        status: ElectionStatus.enCours,
        dateDebut: now.subtract(const Duration(hours: 6)),
        dateFin: now.add(const Duration(hours: 10)),
        totalElecteursInscrits: 125000,
        totalVotes: 42350,
        province: 'Gitega',
        commune: 'Gitega',
        resultatsPublics: true,
        creePar: admin.id,
        votesBiometriques: 31200,
        blockchainRoot: 'b7e2a1f04c9d8e3a5f6b0c1d2e3f4a5b',
        candidats: [
          Candidat(
            id: 'cand-201',
            nom: 'Nkurunziza',
            prenom: 'Dieudonné',
            parti: 'CNDD-FDD',
            biographie: 'Candidat à la mairie de Gitega, ingénieur civil.',
            slogan: 'Gitega moderne et inclusive',
            numeroBulletin: 1,
            couleurParti: '#1EB53A',
            votes: 18900,
            electionId: 'elec-003',
          ),
          Candidat(
            id: 'cand-202',
            nom: 'Bizimana',
            prenom: 'Claudine',
            parti: 'CNL',
            biographie: 'Enseignante et militante communautaire à Gitega.',
            slogan: 'Pour une Gitega qui avance',
            numeroBulletin: 2,
            couleurParti: '#CE1126',
            votes: 15200,
            electionId: 'elec-003',
          ),
          Candidat(
            id: 'cand-203',
            nom: 'Manirakiza',
            prenom: 'Emmanuel',
            parti: 'Indépendant',
            biographie: 'Commerçant et leader associatif de Gitega.',
            slogan: 'L\'indépendance au service du peuple',
            numeroBulletin: 3,
            couleurParti: '#6B7280',
            votes: 8250,
            electionId: 'elec-003',
          ),
        ],
      ),
      Election(
        id: 'elec-004',
        titre: 'Référendum Constitutionnel 2024',
        description:
            'Référendum sur la révision de la Constitution de la République du Burundi.',
        type: ElectionType.referendum,
        status: ElectionStatus.terminee,
        dateDebut: now.subtract(const Duration(days: 400)),
        dateFin: now.subtract(const Duration(days: 399)),
        totalElecteursInscrits: 4200000,
        totalVotes: 3150000,
        resultatsPublics: true,
        creePar: admin.id,
        votesDiaspora: 28000,
        votesBiometriques: 2100000,
        blockchainRoot: 'c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6',
        candidats: [
          Candidat(
            id: 'cand-301',
            nom: 'OUI',
            prenom: '',
            parti: null,
            biographie: 'Approuver la révision constitutionnelle.',
            numeroBulletin: 1,
            couleurParti: '#1EB53A',
            votes: 2205000,
            electionId: 'elec-004',
          ),
          Candidat(
            id: 'cand-302',
            nom: 'NON',
            prenom: '',
            parti: null,
            biographie: 'Rejeter la révision constitutionnelle.',
            numeroBulletin: 2,
            couleurParti: '#CE1126',
            votes: 945000,
            electionId: 'elec-004',
          ),
        ],
      ),
      Election(
        id: 'elec-005',
        titre: 'Élections Sénatoriales 2026',
        description:
            'Élection des sénateurs de la République du Burundi. '
            'Le Sénat assure la représentation des collines et des communautés.',
        type: ElectionType.senatorial,
        status: ElectionStatus.programmee,
        dateDebut: now.add(const Duration(days: 90)),
        dateFin: now.add(const Duration(days: 91)),
        totalElecteursInscrits: 4850000,
        totalVotes: 0,
        resultatsPublics: false,
        creePar: admin.id,
        candidats: [
          Candidat(
            id: 'cand-401',
            nom: 'Liste Nationale Unie',
            prenom: '',
            parti: 'CNDD-FDD',
            biographie: 'Liste sénatoriale du parti au pouvoir.',
            numeroBulletin: 1,
            couleurParti: '#1EB53A',
            electionId: 'elec-005',
          ),
          Candidat(
            id: 'cand-402',
            nom: 'Liste Opposition Unie',
            prenom: '',
            parti: 'CNL',
            biographie: 'Liste sénatoriale de l\'opposition unie.',
            numeroBulletin: 2,
            couleurParti: '#CE1126',
            electionId: 'elec-005',
          ),
        ],
      ),
    ];
  }

  static List<AppNotification> get notifications => [
        AppNotification(
          id: 'notif-001',
          titre: 'Élection en cours !',
          message:
              'L\'Élection Présidentielle 2026 est ouverte. Rendez-vous dans votre bureau de vote ou votez en ligne.',
          type: 'election',
          date: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        AppNotification(
          id: 'notif-002',
          titre: 'Votre inscription est validée',
          message:
              'Félicitations ! Votre carte d\'électeur a été vérifiée. Biométrie enrôlée avec succès.',
          type: 'succes',
          date: DateTime.now().subtract(const Duration(days: 3)),
          lue: true,
        ),
        AppNotification(
          id: 'notif-003',
          titre: 'Rappel : Élections Législatives',
          message:
              'Les élections législatives auront lieu dans 45 jours. Préparez votre carte d\'électeur.',
          type: 'info',
          date: DateTime.now().subtract(const Duration(days: 1)),
        ),
        AppNotification(
          id: 'notif-004',
          titre: 'Résultats partiels disponibles',
          message:
              'Les premiers résultats de l\'élection communale de Gitega sont disponibles.',
          type: 'alerte',
          date: DateTime.now().subtract(const Duration(hours: 5)),
        ),
        AppNotification(
          id: 'notif-005',
          titre: 'Bienvenue sur Vote Burundi',
          message:
              'Murakaza neza ! Découvrez comment voter en toute sécurité et transparence.',
          type: 'info',
          date: DateTime.now().subtract(const Duration(days: 7)),
          lue: true,
        ),
        AppNotification(
          id: 'notif-006',
          titre: 'Vote diaspora activé',
          message:
              'Les Burundais de l\'étranger peuvent désormais voter via les ambassades et consulats.',
          type: 'diaspora',
          date: DateTime.now().subtract(const Duration(hours: 12)),
        ),
        AppNotification(
          id: 'notif-007',
          titre: 'Audit blockchain validé',
          message:
              'La chaîne de blocs électorale a été vérifiée : 100% d\'intégrité confirmée.',
          type: 'securite',
          date: DateTime.now().subtract(const Duration(hours: 8)),
        ),
      ];

  static List<BureauVote> get bureaux => [
        BureauVote(
          nom: 'École Primaire de Gitega Centre',
          code: 'BV-GTE-001',
          province: 'Gitega',
          commune: 'Gitega',
          colline: 'Centre-ville',
          adresse: 'Avenue de l\'Indépendance, Gitega',
          capacite: 800,
          electeursInscrits: 650,
          votesEnregistres: 412,
          latitude: -3.4264,
          longitude: 29.9306,
          aBiometrie: true,
          aConnexion: true,
          responsable: 'Ndayishimiye Jean',
          telephone: '+257 79 111 001',
        ),
        BureauVote(
          nom: 'Lycée de Gitega',
          code: 'BV-GTE-002',
          province: 'Gitega',
          commune: 'Gitega',
          colline: 'Nyabihanga',
          adresse: 'Quartier Nyabihanga, Gitega',
          capacite: 600,
          electeursInscrits: 520,
          votesEnregistres: 298,
          latitude: -3.4300,
          longitude: 29.9350,
          aBiometrie: true,
          aConnexion: true,
          responsable: 'Hakizimana Marie',
          telephone: '+257 79 111 002',
        ),
        BureauVote(
          nom: 'École Communautaire Rohero',
          code: 'BV-BJM-001',
          province: 'Bujumbura Mairie',
          commune: 'Mukaza',
          colline: 'Rohero',
          adresse: 'Avenue du Large, Rohero I',
          capacite: 1000,
          electeursInscrits: 890,
          votesEnregistres: 567,
          latitude: -3.3822,
          longitude: 29.3644,
          aBiometrie: true,
          aConnexion: true,
          responsable: 'Bizimana Paul',
          telephone: '+257 71 222 001',
        ),
        BureauVote(
          nom: 'Centre Culturel Ngagara',
          code: 'BV-BJM-002',
          province: 'Bujumbura Mairie',
          commune: 'Ntahangwa',
          colline: 'Ngagara',
          adresse: 'Quartier Ngagara, Bujumbura',
          capacite: 700,
          electeursInscrits: 580,
          votesEnregistres: 301,
          aBiometrie: false,
          aConnexion: true,
          responsable: 'Niyonkuru Claire',
        ),
        BureauVote(
          nom: 'École Fondamentale de Ngozi',
          code: 'BV-NGZ-001',
          province: 'Ngozi',
          commune: 'Ngozi',
          colline: 'Centre',
          adresse: 'Avenue Principale, Ngozi',
          capacite: 550,
          electeursInscrits: 410,
          votesEnregistres: 189,
          aBiometrie: false,
          aConnexion: false,
          responsable: 'Manirakiza Eric',
        ),
        BureauVote(
          nom: 'Centre de Santé Mutaho',
          code: 'BV-GTE-003',
          province: 'Gitega',
          commune: 'Mutaho',
          colline: 'Mutaho Centre',
          adresse: 'Route de Mutaho',
          capacite: 400,
          electeursInscrits: 320,
          votesEnregistres: 145,
          aBiometrie: false,
          aConnexion: true,
        ),
        BureauVote(
          nom: 'École Primaire Kayanza',
          code: 'BV-KYZ-001',
          province: 'Kayanza',
          commune: 'Kayanza',
          colline: 'Centre',
          adresse: 'Avenue Centrale, Kayanza',
          capacite: 650,
          electeursInscrits: 540,
          votesEnregistres: 278,
          aBiometrie: true,
          aConnexion: true,
        ),
      ];

  static List<BlockchainBlock> get blockchain => [
        BlockchainBlock(
          index: 0,
          hash: '0000a3f8c2e91b7d4e6f0a1c5b8d2e4f7a',
          previousHash: '00000000000000000000000000000000',
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
          electionId: 'elec-001',
          votesCount: 0,
          merkleRoot: 'genesis_block_ceni_burundi_2026',
        ),
        BlockchainBlock(
          index: 1,
          hash: 'a3f8c2e91b7d4e6f0a1c5b8d2e4f7a9c',
          previousHash: '0000a3f8c2e91b7d4e6f0a1c5b8d2e4f7a',
          timestamp: DateTime.now().subtract(const Duration(hours: 20)),
          electionId: 'elec-001',
          votesCount: 250000,
          merkleRoot: 'm1_a8f3c2e91b7d4e6f0a1c5b8d2e4f7a9c',
        ),
        BlockchainBlock(
          index: 2,
          hash: 'b7e2a1f04c9d8e3a5f6b0c1d2e3f4a5b6c',
          previousHash: 'a3f8c2e91b7d4e6f0a1c5b8d2e4f7a9c',
          timestamp: DateTime.now().subtract(const Duration(hours: 14)),
          electionId: 'elec-001',
          votesCount: 480000,
          merkleRoot: 'm2_b7e2a1f04c9d8e3a5f6b0c1d2e3f4a5b',
        ),
        BlockchainBlock(
          index: 3,
          hash: 'c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7',
          previousHash: 'b7e2a1f04c9d8e3a5f6b0c1d2e3f4a5b6c',
          timestamp: DateTime.now().subtract(const Duration(hours: 8)),
          electionId: 'elec-001',
          votesCount: 720000,
          merkleRoot: 'm3_c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6',
        ),
        BlockchainBlock(
          index: 4,
          hash: 'd4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9',
          previousHash: 'c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7',
          timestamp: DateTime.now().subtract(const Duration(hours: 3)),
          electionId: 'elec-001',
          votesCount: 1245780,
          merkleRoot: 'm4_d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9',
        ),
      ];

  static List<Incident> get incidents => [
        Incident(
          type: IncidentType.technique,
          titre: 'Tablette biométrique hors service',
          description:
              'La tablette d\'enrôlement biométrique du bureau BV-NGZ-001 ne s\'allume plus depuis 10h.',
          province: 'Ngozi',
          commune: 'Ngozi',
          bureauVote: 'BV-NGZ-001',
          signalePar: 'Manirakiza Eric',
          priorite: 4,
          date: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        Incident(
          type: IncidentType.irregularite,
          titre: 'File d\'attente excessive',
          description:
              'Plus de 200 personnes en attente depuis 2 heures au bureau Rohero. Manque de personnel.',
          province: 'Bujumbura Mairie',
          commune: 'Mukaza',
          bureauVote: 'BV-BJM-001',
          signalePar: electeur2.id,
          priorite: 3,
          date: DateTime.now().subtract(const Duration(hours: 5)),
        ),
        Incident(
          type: IncidentType.accessibilite,
          titre: 'Accès difficile pour personnes handicapées',
          description:
              'Pas de rampe d\'accès au bureau Lycée de Gitega. Une électrice en fauteuil ne peut pas entrer.',
          province: 'Gitega',
          commune: 'Gitega',
          bureauVote: 'BV-GTE-002',
          signalePar: electeurDemo.id,
          priorite: 5,
          date: DateTime.now().subtract(const Duration(hours: 1)),
          status: IncidentStatus.enCours,
        ),
        Incident(
          type: IncidentType.fraude,
          titre: 'Suspicion de double inscription',
          description:
              'Un électeur aurait tenté de voter avec deux cartes différentes.',
          province: 'Kayanza',
          commune: 'Kayanza',
          bureauVote: 'BV-KYZ-001',
          signalePar: observateur.id,
          priorite: 5,
          anonyme: true,
          date: DateTime.now().subtract(const Duration(hours: 6)),
          status: IncidentStatus.enCours,
        ),
      ];

  static List<CivicLesson> get lessons => [
        CivicLesson(
          titre: 'Pourquoi voter ?',
          categorie: 'Bases',
          icon: '🗳️',
          dureeMinutes: 3,
          points: 10,
          contenu:
              'Le vote est un droit fondamental garanti par la Constitution du Burundi. '
              'Chaque voix compte pour choisir les dirigeants qui orientent l\'avenir du pays. '
              'En votant, vous participez à la démocratie et faites entendre vos priorités : '
              'éducation, santé, emploi, sécurité, infrastructures.\n\n'
              'Au Burundi, le suffrage est universel, égal et secret pour tous les citoyens '
              'âgés de 18 ans et plus, inscrits sur les listes électorales.',
          quiz: [
            CivicQuizQuestion(
              question: 'À partir de quel âge peut-on voter au Burundi ?',
              options: ['16 ans', '18 ans', '21 ans', '25 ans'],
              bonneReponse: 1,
            ),
            CivicQuizQuestion(
              question: 'Le vote au Burundi est :',
              options: [
                'Obligatoire sous peine d\'amende',
                'Un droit libre et secret',
                'Réservé aux hommes',
                'Uniquement en présentiel'
              ],
              bonneReponse: 1,
            ),
          ],
        ),
        CivicLesson(
          titre: 'Comment lire un bulletin',
          categorie: 'Pratique',
          icon: '📋',
          dureeMinutes: 4,
          points: 15,
          contenu:
              'Le bulletin de vote présente les candidats avec leur numéro, leur nom, '
              'leur parti et parfois leur photo ou symbole.\n\n'
              '1. Identifiez le candidat de votre choix\n'
              '2. Cochez UNIQUEMENT une case\n'
              '3. Ne signez pas et n\'écrivez rien d\'autre\n'
              '4. Pliez le bulletin et déposez-le dans l\'urne\n\n'
              'En ligne : sélectionnez un candidat, confirmez, et conservez votre reçu hash.',
          quiz: [
            CivicQuizQuestion(
              question: 'Que se passe-t-il si vous cochez deux candidats ?',
              options: [
                'Les deux votes comptent',
                'Le bulletin est nul',
                'Le premier choix compte',
                'On vous redonne un bulletin'
              ],
              bonneReponse: 1,
            ),
          ],
        ),
        CivicLesson(
          titre: 'Vos droits d\'électeur',
          categorie: 'Droits',
          icon: '⚖️',
          dureeMinutes: 5,
          points: 20,
          contenu:
              'En tant qu\'électeur burundais, vous avez le droit de :\n\n'
              '• Voter librement sans intimidation\n'
              '• Le secret de votre vote\n'
              '• Accéder à votre bureau de vote\n'
              '• Signaler toute irrégularité\n'
              '• Consulter les résultats publics\n'
              '• Demander assistance si vous êtes en situation de handicap\n'
              '• Voter depuis l\'étranger si vous êtes diaspora enregistrée\n\n'
              'Personne ne peut vous forcer à révéler pour qui vous avez voté.',
          quiz: [
            CivicQuizQuestion(
              question: 'Le secret du vote signifie :',
              options: [
                'Que le vote n\'est pas compté',
                'Que personne ne peut savoir pour qui vous avez voté',
                'Que seuls les administrateurs voient votre choix',
                'Que le résultat reste secret'
              ],
              bonneReponse: 1,
            ),
          ],
        ),
        CivicLesson(
          titre: 'Sécurité numérique du vote',
          categorie: 'Tech',
          icon: '🔐',
          dureeMinutes: 6,
          points: 25,
          contenu:
              'Vote Burundi utilise plusieurs couches de sécurité :\n\n'
              '1. Authentification (email/NCE + mot de passe + OTP)\n'
              '2. Vérification biométrique optionnelle\n'
              '3. Un seul vote par électeur et par élection\n'
              '4. Hash cryptographique unique par vote\n'
              '5. Chaîne de blocs (blockchain) pour l\'audit\n'
              '6. QR code de vérification du reçu\n'
              '7. Journal d\'audit immuable\n\n'
              'Votre choix de candidat n\'est jamais lié publiquement à votre identité. '
              'Seul le fait que vous avez voté est tracé.',
          quiz: [
            CivicQuizQuestion(
              question: 'À quoi sert le hash de votre vote ?',
              options: [
                'À révéler votre choix',
                'À prouver que votre vote a été enregistré sans le modifier',
                'À voter une deuxième fois',
                'À identifier votre candidat'
              ],
              bonneReponse: 1,
            ),
          ],
        ),
        CivicLesson(
          titre: 'La CENI : rôle et mission',
          categorie: 'Institutions',
          icon: '🏛️',
          dureeMinutes: 4,
          points: 15,
          contenu:
              'La Commission Électorale Nationale Indépendante (CENI) organise, '
              'supervise et proclame les résultats des élections au Burundi.\n\n'
              'Ses missions principales :\n'
              '• Tenue du fichier électoral\n'
              '• Organisation logistique des scrutins\n'
              '• Formation des agents électoraux\n'
              '• Sensibilisation des citoyens\n'
              '• Proclamation des résultats\n'
              '• Gestion des contentieux électoraux\n\n'
              'Siège : Gitega, capitale politique du Burundi.',
          quiz: [
            CivicQuizQuestion(
              question: 'Où se trouve le siège de la CENI ?',
              options: ['Bujumbura', 'Gitega', 'Ngozi', 'Rumonge'],
              bonneReponse: 1,
            ),
          ],
        ),
      ];

  static List<ImpactMetric> get impactMetrics => [
        ImpactMetric(
          titre: 'Électeurs inscrits',
          valeur: '4.85',
          unite: 'M',
          description: 'Citoyens burundais inscrits sur les listes électorales',
          evolution: 3.2,
          icon: '👥',
          categorie: 'gouvernance',
        ),
        ImpactMetric(
          titre: 'Taux de digitalisation',
          valeur: '67',
          unite: '%',
          description: 'Bureaux équipés de tablettes et connexion',
          evolution: 18.5,
          icon: '💻',
          categorie: 'tech',
        ),
        ImpactMetric(
          titre: 'Couverture biométrique',
          valeur: '54',
          unite: '%',
          description: 'Électeurs enrôlés avec empreintes digitales',
          evolution: 22.0,
          icon: '指紋',
          categorie: 'tech',
        ),
        ImpactMetric(
          titre: 'Vote diaspora',
          valeur: '42.3',
          unite: 'K',
          description: 'Votes enregistrés depuis l\'étranger',
          evolution: 45.0,
          icon: '🌍',
          categorie: 'social',
        ),
        ImpactMetric(
          titre: 'Intégrité blockchain',
          valeur: '100',
          unite: '%',
          description: 'Blocs validés sans altération',
          evolution: 0,
          icon: '🔗',
          categorie: 'tech',
        ),
        ImpactMetric(
          titre: 'Incidents résolus',
          valeur: '94',
          unite: '%',
          description: 'Signalements traités sous 48h',
          evolution: 8.0,
          icon: '✅',
          categorie: 'gouvernance',
        ),
        ImpactMetric(
          titre: 'Coût par vote',
          valeur: '0.12',
          unite: '\$',
          description: 'Coût unitaire du vote électronique vs 1.80\$ papier',
          evolution: -93.0,
          icon: '💰',
          categorie: 'economique',
        ),
        ImpactMetric(
          titre: 'Provinces couvertes',
          valeur: '18',
          unite: '/18',
          description: 'Couverture nationale complète',
          evolution: 0,
          icon: '🗺️',
          categorie: 'gouvernance',
        ),
        ImpactMetric(
          titre: 'Femmes électrices',
          valeur: '51.5',
          unite: '%',
          description: 'Part des femmes dans le corps électoral',
          evolution: 1.2,
          icon: '👩',
          categorie: 'social',
        ),
        ImpactMetric(
          titre: 'Temps moyen de vote',
          valeur: '47',
          unite: 'sec',
          description: 'Durée moyenne d\'un vote électronique sécurisé',
          evolution: -35.0,
          icon: '⏱️',
          categorie: 'tech',
        ),
        ImpactMetric(
          titre: 'ROI digitalisation',
          valeur: '4.2',
          unite: 'x',
          description: 'Retour sur investissement de la plateforme vs papier',
          evolution: 15.0,
          icon: '📈',
          categorie: 'economique',
        ),
        ImpactMetric(
          titre: 'Confiance citoyens',
          valeur: '78',
          unite: '%',
          description: 'Indice de confiance mesuré par sondage post-vote',
          evolution: 12.0,
          icon: '🤝',
          categorie: 'social',
        ),
      ];

  static List<Partenaire> get partenaires => [
        Partenaire(
          nom: 'PNUD Burundi',
          type: 'bailleur',
          pays: 'International',
          description:
              'Appui technique et financier à la gouvernance électorale.',
        ),
        Partenaire(
          nom: 'Union Africaine',
          type: 'gouvernement',
          pays: 'Afrique',
          description: 'Observation électorale et standards continentaux.',
        ),
        Partenaire(
          nom: 'Union Européenne',
          type: 'bailleur',
          pays: 'Europe',
          description: 'Financement de la modernisation du fichier électoral.',
        ),
        Partenaire(
          nom: 'Banque Mondiale',
          type: 'bailleur',
          pays: 'International',
          description: 'Programme d\'identité numérique et inclusion.',
        ),
        Partenaire(
          nom: 'Diaspora Burundi Europe',
          type: 'diaspora',
          pays: 'Belgique / France / Allemagne',
          description: 'Mobilisation et sensibilisation des Burundais de l\'étranger.',
        ),
        Partenaire(
          nom: 'Open Source Election Tech',
          type: 'tech',
          pays: 'International',
          description: 'Standards open-source pour le vote électronique sécurisé.',
        ),
        Partenaire(
          nom: 'CENI Rwanda (échange)',
          type: 'gouvernement',
          pays: 'Rwanda',
          description: 'Coopération régionale sur les bonnes pratiques électorales.',
        ),
        Partenaire(
          nom: 'Transparency International',
          type: 'ong',
          pays: 'International',
          description: 'Audit indépendant et lutte anti-corruption électorale.',
        ),
      ];

  static List<PointDiaspora> get pointsDiaspora => [
        PointDiaspora(
          nom: 'Ambassade du Burundi',
          pays: 'Belgique',
          ville: 'Bruxelles',
          type: 'ambassade',
          electeursInscrits: 12500,
          votesEnregistres: 8340,
          adresse: 'Avenue Louise, Bruxelles',
          telephone: '+32 2 000 0000',
        ),
        PointDiaspora(
          nom: 'Ambassade du Burundi',
          pays: 'France',
          ville: 'Paris',
          type: 'ambassade',
          electeursInscrits: 9800,
          votesEnregistres: 6120,
          adresse: 'Paris 16e',
        ),
        PointDiaspora(
          nom: 'Consulat du Burundi',
          pays: 'Canada',
          ville: 'Ottawa',
          type: 'consulat',
          electeursInscrits: 4200,
          votesEnregistres: 2890,
        ),
        PointDiaspora(
          nom: 'Ambassade du Burundi',
          pays: 'États-Unis',
          ville: 'Washington D.C.',
          type: 'ambassade',
          electeursInscrits: 5600,
          votesEnregistres: 3450,
        ),
        PointDiaspora(
          nom: 'Ambassade du Burundi',
          pays: 'Afrique du Sud',
          ville: 'Pretoria',
          type: 'ambassade',
          electeursInscrits: 3100,
          votesEnregistres: 1980,
        ),
        PointDiaspora(
          nom: 'Consulat du Burundi',
          pays: 'Allemagne',
          ville: 'Berlin',
          type: 'consulat',
          electeursInscrits: 2800,
          votesEnregistres: 1650,
        ),
        PointDiaspora(
          nom: 'Centre de vote diaspora',
          pays: 'Ouganda',
          ville: 'Kampala',
          type: 'centre_vote',
          electeursInscrits: 7400,
          votesEnregistres: 5200,
        ),
        PointDiaspora(
          nom: 'Ambassade du Burundi',
          pays: 'Kenya',
          ville: 'Nairobi',
          type: 'ambassade',
          electeursInscrits: 1900,
          votesEnregistres: 1120,
        ),
      ];

  static List<AuditLog> get auditLogs => [
        AuditLog(
          action: 'OUVERTURE_SCRUTIN',
          acteur: 'Système CENI',
          details: 'Ouverture de l\'Élection Présidentielle 2026',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          hash: 'AUD-001-A3F8',
          niveau: 'success',
        ),
        AuditLog(
          action: 'BLOC_CREE',
          acteur: 'Blockchain Engine',
          details: 'Bloc #4 miné — 1 245 780 votes agrégés',
          timestamp: DateTime.now().subtract(const Duration(hours: 3)),
          hash: 'AUD-002-D4E5',
          niveau: 'info',
        ),
        AuditLog(
          action: 'INCIDENT_SIGNALE',
          acteur: 'Observateur',
          details: 'Suspicion de double inscription — Kayanza',
          timestamp: DateTime.now().subtract(const Duration(hours: 6)),
          hash: 'AUD-003-B7E2',
          niveau: 'warning',
        ),
        AuditLog(
          action: 'BIOMETRIE_VALIDEE',
          acteur: 'Système',
          details: 'Enrôlement biométrique de 890 120 électeurs confirmé',
          timestamp: DateTime.now().subtract(const Duration(hours: 10)),
          hash: 'AUD-004-C1D2',
          niveau: 'success',
        ),
        AuditLog(
          action: 'VOTE_DIASPORA',
          acteur: 'Ambassade Bruxelles',
          details: '8 340 votes diaspora Belgique synchronisés',
          timestamp: DateTime.now().subtract(const Duration(hours: 4)),
          hash: 'AUD-005-E9F0',
          niveau: 'info',
        ),
        AuditLog(
          action: 'ACCES_ADMIN',
          acteur: 'admin@vote.bi',
          details: 'Connexion panneau d\'administration',
          timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
          hash: 'AUD-006-F1A2',
          niveau: 'info',
        ),
        AuditLog(
          action: 'RESULTATS_PUBLIES',
          acteur: 'CENI',
          details: 'Publication résultats partiels Présidentielle',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          hash: 'AUD-007-A1B2',
          niveau: 'success',
        ),
      ];
}
