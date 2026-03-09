import 'dart:ui';

/// Chaînes de l’app en français, anglais et arabe (paramètres + Comment jouer).
abstract final class AppStrings {
  static const Map<String, Map<String, String>> _data = {
    'settings_title': {
      'fr': 'Paramètres',
      'en': 'Settings',
      'ar': 'الإعدادات',
    },
    'language': {
      'fr': 'Langue',
      'en': 'Language',
      'ar': 'اللغة',
    },
    'sound': {
      'fr': 'Son',
      'en': 'Sound',
      'ar': 'الصوت',
    },
    'sound_subtitle': {
      'fr': 'Volume et effets',
      'en': 'Volume and effects',
      'ar': 'الصوت والتأثيرات',
    },
    'notifications': {
      'fr': 'Notifications',
      'en': 'Notifications',
      'ar': 'الإشعارات',
    },
    'notifications_subtitle': {
      'fr': 'Invitations, rappels',
      'en': 'Invitations, reminders',
      'ar': 'الدعوات والتذكيرات',
    },
    'how_to_play': {
      'fr': 'Comment jouer',
      'en': 'How to play',
      'ar': 'كيفية اللعب',
    },
    'how_to_play_subtitle': {
      'fr': 'Règles et objectifs',
      'en': 'Rules and objectives',
      'ar': 'القواعد والأهداف',
    },
    'coming_soon': {
      'fr': 'Bientôt disponible',
      'en': 'Coming soon',
      'ar': 'قريباً',
    },
    // --- Comment jouer (page) ---
    'how_to_play_title': {
      'fr': 'Comment jouer à la Mafia',
      'en': 'How to play Mafia',
      'ar': 'كيفية لعب المافيا',
    },
    'how_to_play_intro': {
      'fr': 'La Mafia est un jeu de déduction et de rôle secret. Les villageois doivent éliminer les mafieux, les mafieux doivent éliminer les villageois.',
      'en': 'Mafia is a game of deduction and secret roles. Villagers must eliminate the mafia, the mafia must eliminate the villagers.',
      'ar': 'المافيا لعبة استنتاج وأدوار سرية. على القرويين التخلص من المافيا، وعلى المافيا التخلص من القرويين.',
    },
    'section_objective': {
      'fr': 'Objectif',
      'en': 'Objective',
      'ar': 'الهدف',
    },
    'section_objective_text': {
      'fr': '• Village : éliminer tous les mafieux.\n• Mafia : être en égalité ou supérieurs en nombre aux villageois.\n• Neutres (ex. Joker) : atteindre leur objectif propre.',
      'en': '• Village: eliminate all mafia.\n• Mafia: be equal or greater in number than villagers.\n• Neutrals (e.g. Joker): achieve their own goal.',
      'ar': '• القرية: إقصاء جميع المافيا.\n• المافيا: أن تتساوى أو تفوق عدد القرويين.\n• المحايدون (مثل الجوكر): تحقيق هدفهم الخاص.',
    },
    'section_phases': {
      'fr': 'Phases du jeu',
      'en': 'Game phases',
      'ar': 'مراحل اللعبة',
    },
    'section_phases_text': {
      'fr': '• Nuit : les rôles spéciaux agissent (Détective, Docteur, Mafia…). Chacun choisit une cible en secret.\n• Jour : tout le monde se réveille. Discussion et débat.\n• Vote : les joueurs votent pour éliminer un suspect. La majorité décide.\n• Élimination : le joueur éliminé quitte la partie (son rôle peut être révélé selon les options).',
      'en': '• Night: special roles act (Detective, Doctor, Mafia…). Each chooses a target in secret.\n• Day: everyone wakes up. Discussion and debate.\n• Vote: players vote to eliminate a suspect. Majority wins.\n• Elimination: the eliminated player leaves the game (their role may be revealed depending on options).',
      'ar': '• الليل: الأدوار الخاصة تتحرك (المحقق، الطبيب، المافيا…). كل واحد يختار هدفاً سراً.\n• النهار: الجميع يستيقظ. نقاش وجدال.\n• التصويت: اللاعبون يصوتون لإقصاء مشتبه. الأغلبية تقرر.\n• الإقصاء: اللاعب المقصى يغادر اللعبة (قد يُكشف دوره حسب الخيارات).',
    },
    'section_roles': {
      'fr': 'Rôles principaux',
      'en': 'Main roles',
      'ar': 'الأدوار الرئيسية',
    },
    'section_roles_text': {
      'fr': '• Villageois : pas de pouvoir la nuit, votent le jour.\n• Détective : peut enquêter sur un joueur (camp révélé ou non selon les règles).\n• Docteur : peut protéger ou soigner un joueur.\n• Mafia : se réveillent la nuit et choisissent une victime à éliminer.\n• Autres rôles (Gardien, Espion, etc.) : voir la description en jeu.',
      'en': '• Villager: no power at night, vote during the day.\n• Detective: can investigate a player (camp revealed or not by rules).\n• Doctor: can protect or heal a player.\n• Mafia: wake at night and choose a victim to eliminate.\n• Other roles (Guardian, Spy, etc.): see in-game description.',
      'ar': '• القروي: لا يملك قدرة ليلاً، يصوت نهاراً.\n• المحقق: يستطيع التحقق من لاعب (يُكشف المعسكر أم لا حسب القواعد).\n• الطبيب: يستطيع حماية أو علاج لاعب.\n• المافيا: يستيقظون ليلاً ويختارون ضحية للإقصاء.\n• أدوار أخرى (الحارس، الجاسوس…): راجع الوصف في اللعبة.',
    },
    'section_tips': {
      'fr': 'Conseils',
      'en': 'Tips',
      'ar': 'نصائح',
    },
    'section_tips_text': {
      'fr': '• Observez les votes et les absences.\n• Les mafieux évitent souvent de voter contre les leurs.\n• Utilisez le chat vocal en phase jour pour débattre.\n• Ne révélez pas votre rôle sans raison.',
      'en': '• Watch votes and absences.\n• Mafia often avoid voting against their own.\n• Use voice chat during the day phase to debate.\n• Don’t reveal your role without reason.',
      'ar': '• راقب التصويتات والغيابات.\n• المافيا يتجنبون غالباً التصويت ضد بعضهم.\n• استخدم الدردشة الصوتية في النهار للنقاش.\n• لا تكشف دورك دون سبب.',
    },
    // --- Libellés immersifs (phases) ---
    'phase_night_title': {
      'fr': 'Le Conseil s\'assemble',
      'en': 'The Council convenes',
      'ar': 'المجلس يجتمع',
    },
    'phase_day_title': {
      'fr': 'L\'aube du jugement',
      'en': 'Dawn of judgment',
      'ar': 'فجر الحكم',
    },
    'phase_vote_title': {
      'fr': 'Le vote des pairs',
      'en': 'The vote of peers',
      'ar': 'تصويت الأقران',
    },
    'phase_elimination_title': {
      'fr': 'L\'exclusion',
      'en': 'The exclusion',
      'ar': 'الإقصاء',
    },
    'phase_night_subtitle': {
      'fr': 'Sélectionnez une cible',
      'en': 'Select a target',
      'ar': 'اختر هدفاً',
    },
    'players_alive': {
      'fr': 'Joueurs en vie',
      'en': 'Players alive',
      'ar': 'اللاعبون الأحياء',
    },
    'elimination_was_eliminated': {
      'fr': 'a été éliminé.',
      'en': 'was eliminated.',
      'ar': 'تم إقصاؤه.',
    },
    'elimination_role_was': {
      'fr': 'Il était...',
      'en': 'They were...',
      'ar': 'كان...',
    },
    'button_continue': {
      'fr': 'Continuer',
      'en': 'Continue',
      'ar': 'متابعة',
    },
    // --- Événements d'environnement ---
    'env_event_title': {
      'fr': 'Événement de la Société',
      'en': 'Society event',
      'ar': 'حدث الجمعية',
    },
    'env_event_nuit_blanche': {
      'fr': 'Nuit blanche',
      'en': 'White night',
      'ar': 'ليلة بيضاء',
    },
    'env_event_nuit_blanche_desc': {
      'fr': 'Cette nuit, personne ne peut être éliminé. La Mafia et le Docteur sont neutralisés.',
      'en': 'Tonight, no one can be eliminated. Mafia and Doctor are neutralized.',
      'ar': 'هذه الليلة لا يمكن إقصاء أحد. المافيا والطبيب محايدان.',
    },
    'env_event_double_vote': {
      'fr': 'Double vote',
      'en': 'Double vote',
      'ar': 'تصويت مزدوج',
    },
    'env_event_double_vote_desc': {
      'fr': 'Le prochain vote comptera double pour tous les joueurs.',
      'en': 'The next vote will count double for all players.',
      'ar': 'التصويت القادم سيُحسب مزدوجاً للجميع.',
    },
    'env_event_revelation': {
      'fr': 'Révélation partielle',
      'en': 'Partial revelation',
      'ar': 'كشف جزئي',
    },
    'env_event_revelation_desc': {
      'fr': 'Un membre du village a été protégé cette nuit.',
      'en': 'A villager was protected tonight.',
      'ar': 'تم حماية أحد أفراد القرية هذه الليلة.',
    },
    'env_event_silence': {
      'fr': 'Silence',
      'en': 'Silence',
      'ar': 'صمت',
    },
    'env_event_silence_desc': {
      'fr': 'Le vocal sera désactivé pendant la prochaine phase de jour.',
      'en': 'Voice chat will be disabled during the next day phase.',
      'ar': 'سيتم تعطيل الصوت في مرحلة النهار القادمة.',
    },
    'env_event_default': {
      'fr': 'Événement spécial',
      'en': 'Special event',
      'ar': 'حدث خاص',
    },
    'env_event_default_desc': {
      'fr': 'La Société décrète un changement des règles pour cette phase.',
      'en': 'The Society decrees a rule change for this phase.',
      'ar': 'تقرر الجمعية تغييراً في القواعد لهذه المرحلة.',
    },
    // --- Mode spectateur ---
    'spectator_night_title': {
      'fr': 'Vous observez',
      'en': 'You are observing',
      'ar': 'أنت تشاهد',
    },
    'spectator_night_desc': {
      'fr': 'La nuit tombe. Vous avez été éliminé ; vous pouvez suivre la suite de la partie.',
      'en': 'Night falls. You have been eliminated; you can watch the rest of the game.',
      'ar': 'ينزل الليل. تم إقصاؤك؛ يمكنك متابعة بقية اللعبة.',
    },
    'spectator_vote_desc': {
      'fr': 'Vous observez le vote. Vous ne pouvez plus participer.',
      'en': 'You are observing the vote. You can no longer participate.',
      'ar': 'أنت تشاهد التصويت. لم يعد بإمكانك المشاركة.',
    },
    // --- Rituel d'entrée (début de partie) ---
    'ritual_welcome': {
      'fr': 'Bienvenue dans la Société.',
      'en': 'Welcome to the Society.',
      'ar': 'مرحباً بك في الجمعية.',
    },
    'ritual_role': {
      'fr': 'Ton rôle te sera révélé.',
      'en': 'Your role will be revealed.',
      'ar': 'سيُكشف دورك.',
    },
    'ritual_trust': {
      'fr': 'Fais confiance à personne.',
      'en': 'Trust no one.',
      'ar': 'لا تثق بأحد.',
    },
    'ritual_enter': {
      'fr': 'Entrer',
      'en': 'Enter',
      'ar': 'دخول',
    },
    // --- Succès (achievements) ---
    'achievements_title': {
      'fr': 'Succès',
      'en': 'Achievements',
      'ar': 'الإنجازات',
    },
    'ach_first_game': {
      'fr': 'Première partie',
      'en': 'First game',
      'ar': 'أول لعبة',
    },
    'ach_first_game_desc': {
      'fr': 'Terminer une partie.',
      'en': 'Complete one game.',
      'ar': 'إكمال لعبة واحدة.',
    },
    'ach_first_win': {
      'fr': 'Première victoire',
      'en': 'First win',
      'ar': 'أول فوز',
    },
    'ach_first_win_desc': {
      'fr': 'Gagner une partie (village, mafia ou joker).',
      'en': 'Win one game (village, mafia or joker).',
      'ar': 'الفوز بلعبة واحدة (قرية، مافيا أو جوكر).',
    },
    'ach_village_win': {
      'fr': 'Justice du village',
      'en': 'Village justice',
      'ar': 'عدالة القرية',
    },
    'ach_village_win_desc': {
      'fr': 'Le village remporte une partie.',
      'en': 'The village wins a game.',
      'ar': 'تفوز القرية بلعبة.',
    },
    'ach_mafia_win': {
      'fr': 'L\'ombre triomphe',
      'en': 'Shadow triumphs',
      'ar': 'انتصار الظل',
    },
    'ach_mafia_win_desc': {
      'fr': 'La mafia remporte une partie.',
      'en': 'The mafia wins a game.',
      'ar': 'تفوز المافيا بلعبة.',
    },
    'ach_joker_win': {
      'fr': 'Le chaos gagne',
      'en': 'Chaos wins',
      'ar': 'الفوز بالفوضى',
    },
    'ach_joker_win_desc': {
      'fr': 'Le Joker remporte une partie.',
      'en': 'The Joker wins a game.',
      'ar': 'يفوز الجوكر بلعبة.',
    },
    'ach_ten_games': {
      'fr': 'Habitué',
      'en': 'Regular',
      'ar': 'معتاد',
    },
    'ach_ten_games_desc': {
      'fr': 'Jouer 10 parties.',
      'en': 'Play 10 games.',
      'ar': 'لعب 10 ألعاب.',
    },
    'ach_detective': {
      'fr': 'Enquêteur',
      'en': 'Detective',
      'ar': 'محقق',
    },
    'ach_detective_desc': {
      'fr': 'Jouer une partie en tant que Détective.',
      'en': 'Play one game as Detective.',
      'ar': 'لعب لعبة واحدة كمحقق.',
    },
    'ach_doctor': {
      'fr': 'Sauveur',
      'en': 'Saviour',
      'ar': 'منقذ',
    },
    'ach_doctor_desc': {
      'fr': 'Jouer une partie en tant que Docteur.',
      'en': 'Play one game as Doctor.',
      'ar': 'لعب لعبة واحدة كطبيب.',
    },
    'ach_survivor': {
      'fr': 'Survivant',
      'en': 'Survivor',
      'ar': 'ناجٍ',
    },
    'ach_survivor_desc': {
      'fr': 'Jouer 5 parties.',
      'en': 'Play 5 games.',
      'ar': 'لعب 5 ألعاب.',
    },
    'stats_title': {
      'fr': 'Statistiques',
      'en': 'Statistics',
      'ar': 'الإحصائيات',
    },
    'stats_games_played': {
      'fr': 'Parties jouées',
      'en': 'Games played',
      'ar': 'ألعاب لعبت',
    },
    'stats_victories': {
      'fr': 'Victoires',
      'en': 'Victories',
      'ar': 'انتصارات',
    },
    'stats_win_rate': {
      'fr': 'Taux de victoire',
      'en': 'Win rate',
      'ar': 'معدل الفوز',
    },
    'stats_village_wins': {
      'fr': 'Victoires village',
      'en': 'Village wins',
      'ar': 'انتصارات القرية',
    },
    'stats_mafia_wins': {
      'fr': 'Victoires mafia',
      'en': 'Mafia wins',
      'ar': 'انتصارات المافيا',
    },
    'stats_joker_wins': {
      'fr': 'Victoires Joker',
      'en': 'Joker wins',
      'ar': 'انتصارات الجوكر',
    },
    // --- Tutoriel première partie ---
    'tutorial_got_it': {
      'fr': 'Compris',
      'en': 'Got it',
      'ar': 'فهمت',
    },
    'tutorial_dont_show_again': {
      'fr': 'Ne plus afficher',
      'en': "Don't show again",
      'ar': 'عدم العرض مرة أخرى',
    },
    'tutorial_night_tip': {
      'fr': 'En tant que %s, sélectionnez une cible ci-dessous puis validez.',
      'en': 'As %s, select a target below then confirm.',
      'ar': 'بصفتك %s، اختر هدفاً أدناه ثم أكد.',
    },
    'tutorial_day_tip': {
      'fr': 'Discutez avec les autres joueurs. Utilisez le micro si activé.',
      'en': 'Discuss with other players. Use the mic if enabled.',
      'ar': 'ناقش مع اللاعبين الآخرين. استخدم الميكروفون إن كان مفعّلاً.',
    },
    'tutorial_vote_tip': {
      'fr': 'Votez pour éliminer un suspect. La majorité décide.',
      'en': 'Vote to eliminate a suspect. Majority decides.',
      'ar': 'صوّت لإقصاء مشتبه. الأغلبية تقرر.',
    },
  };

  static String get(Locale locale, String key) {
    final code = locale.languageCode;
    final fallback = _data[key]!['en'] ?? key;
    return _data[key]?[code] ?? _data[key]?['en'] ?? fallback;
  }
}
