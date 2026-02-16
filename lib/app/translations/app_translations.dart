import 'package:get/get.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    // --- ENGLISH (DEFAULT) ---
    'en_US': {
      // General UI
      'ai_advisor': 'AI Advisor',
      'welcome': 'Welcome! 👋',
      'personalize': "Let's personalize your weather experience.",
      'select_lang': 'Select Language',
      'i_am_a': 'I am a...',
      'get_started': 'Get Started',
      'details': 'Details',
      'humidity': 'Humidity',
      'wind': 'Wind',
      'uv_index': 'UV Index',
      'today': 'Today',
      'listen': 'Listen',
      'stop': 'Stop',
      
      // Dialogs & Errors (NEW)
      'required': 'Required',
      'select_role_first': 'Please select a role first.',
      'tell_us_more': 'Tell us more',
      'select_applies': 'Select what applies to you',
      'confirm_selection': 'Confirm Selection',

      // Roles & Descriptions
      'role_farmer': 'Farmer',
      'desc_farmer': 'Crop & Soil Insights',
      'role_fisherman': 'Fisherman',
      'desc_fisherman': 'Marine & Tide Alerts',
      'role_commuter': 'Commuter',
      'desc_commuter': 'Traffic & Flood Safety',
      'role_general': 'General',
      'desc_general': 'Daily Updates',

      // Options (Farmer)
      'Cocoa': 'Cocoa',
      'Maize': 'Maize',
      'Cassava': 'Cassava',
      'Yam': 'Yam',
      'Vegetables': 'Vegetables',
      'Rice': 'Rice',

      // Options (Fisherman)
      'Canoe (Inshore)': 'Canoe (Inshore)',
      'Deep Sea': 'Deep Sea',
      'Lagoon/River': 'Lagoon/River',
      'Fish Processor': 'Fish Processor',

      // Options (Commuter)
      'Trotro': 'Trotro',
      'Private Car': 'Private Car',
      'Motorbike (Okada)': 'Motorbike (Okada)',
      'Pedestrian': 'Pedestrian',

      // Options (General)
      'Outdoor Events': 'Outdoor Events',
      'Home Safety': 'Home Safety',
      'Health': 'Health',

      
    },

    // --- FRENCH ---
    'fr_FR': {
      // General UI
      'ai_advisor': 'Conseiller IA',
      'welcome': 'Bienvenue! 👋',
      'personalize': "Personnalisons votre météo.",
      'select_lang': 'Choisir la langue',
      'i_am_a': 'Je suis un...',
      'get_started': 'Commencer',
      'details': 'Détails',
      'humidity': 'Humidité',
      'wind': 'Vent',
      'uv_index': 'Indice UV',
      'today': "Aujourd'hui",
      'listen': 'Écouter',
      'stop': 'Arrêter',

      // Dialogs & Errors (NEW)
      'required': 'Requis',
      'select_role_first': "Veuillez d'abord sélectionner un rôle.",
      'tell_us_more': 'Dites-nous en plus',
      'select_applies': 'Sélectionnez ce qui vous concerne',
      'confirm_selection': 'Confirmer la sélection',

      // Roles & Descriptions
      'role_farmer': 'Agriculteur',
      'desc_farmer': 'Conseils sols et cultures',
      'role_fisherman': 'Pêcheur',
      'desc_fisherman': 'Alertes marées et mer',
      'role_commuter': 'Navetteur',
      'desc_commuter': 'Sécurité routière et inondations',
      'role_general': 'Général',
      'desc_general': 'Mises à jour quotidiennes',

      // Options (Farmer)
      'Cocoa': 'Cacao',
      'Maize': 'Maïs',
      'Cassava': 'Manioc',
      'Yam': 'Igname',
      'Vegetables': 'Légumes',
      'Rice': 'Riz',

      // Options (Fisherman)
      'Canoe (Inshore)': 'Pirogue (Côtier)',
      'Deep Sea': 'Haute Mer',
      'Lagoon/River': 'Lagune/Rivière',
      'Fish Processor': 'Transformateur de poisson',

      // Options (Commuter)
      'Trotro': 'Trotro / Minibus',
      'Private Car': 'Voiture privée',
      'Motorbike (Okada)': 'Moto (Okada)',
      'Pedestrian': 'Piéton',

      // Options (General)
      'Outdoor Events': 'Événements en plein air',
      'Home Safety': 'Sécurité domestique',
      'Health': 'Santé',
    },

    // --- TWI (AKAN) ---
    'ak_GH': {
      // General UI
      'ai_advisor': 'AI Afotupafoɔ',
      'welcome': 'Akwaaba! 👋',
      'personalize': "Yɛbɛ siesie wiem tebea no ama wo.",
      'select_lang': 'Paw Kasa',
      'i_am_a': 'Me yɛ...',
      'get_started': 'Hyɛ Ase',
      'details': 'Nkyerɛkyerɛmu',
      'humidity': 'Ahuhuro',
      'wind': 'Mframa',
      'uv_index': 'Owia',
      'today': 'Ɛnnɛ',
      'listen': 'Tie',
      'stop': 'Gyae',

      // Dialogs & Errors (NEW)
      'required': 'Hia',
      'select_role_first': 'Mesrɛ wo, paw dwumadie biako.',
      'tell_us_more': 'Ka pii kyerɛ yɛn',
      'select_applies': 'Paw deɛ ɛfa wo ho',
      'confirm_selection': 'Pene So',

      // Roles & Descriptions
      'role_farmer': 'Okuafo',
      'desc_farmer': 'Nnuaba & Asase Ho Afotu',
      'role_fisherman': 'Ɔpouni',
      'desc_fisherman': 'Po & Asorɔkye Ho Nkaebɔ',
      'role_commuter': 'Akwantufoɔ',
      'desc_commuter': 'Kwan So & Nsuo Ho Ahobammɔ',
      'role_general': 'Amansan',
      'desc_general': 'Da Biara Nsɛm',

      // Options (Farmer)
      'Cocoa': 'Kookoo',
      'Maize': 'Aburoo',
      'Cassava': 'Bankye',
      'Yam': 'Bayerɛ',
      'Vegetables': 'Atosodeɛ',
      'Rice': 'Ɛmo',

      // Options (Fisherman)
      'Canoe (Inshore)': 'Kodoɔ (Mpoano)',
      'Deep Sea': 'Po Kɛseɛ Mu',
      'Lagoon/River': 'Ate / Asuo',
      'Fish Processor': 'Mpataa Yɛ',

      // Options (Commuter)
      'Trotro': 'Trotro',
      'Private Car': 'Ankorankoro Kar',
      'Motorbike (Okada)': 'Okada / Prɛgia',
      'Pedestrian': 'Onantefoɔ',

      // Options (General)
      'Outdoor Events': 'Abɔnten Dwumadi',
      'Home Safety': 'Fie Ahobammɔ',
      'Health': 'Apɔmuden',
    },

    // --- GA ---
    'ga_GH': {
      // General UI
      'ai_advisor': 'AI Ŋaawolɔ',
      'welcome': 'Atuu! 👋',
      'personalize': "Ha wɔ to ŋwɛi teemo lɛ he gbɛjianɔ.",
      'select_lang': 'Hala Wiemɔ',
      'i_am_a': 'Mi ji...',
      'get_started': 'Je Shishi',
      'details': 'Mli',
      'humidity': 'La',
      'wind': 'Kɔɔyɔɔ',
      'uv_index': 'Hulu',
      'today': 'Ŋmɛnɛ',
      'listen': 'Bo Toi',
      'stop': 'Kpa',

      // Dialogs & Errors (NEW)
      'required': 'He Hiaa',
      'select_role_first': 'Ofainɛ, halamɔ nitsumɔ kome.',
      'tell_us_more': 'Gbaa wɔ babaoo',
      'select_applies': 'Halamɔ nɔ ni kɔɔ ohe',
      'confirm_selection': 'Mɔ mli',

      // Roles & Descriptions
      'role_farmer': 'Okwaafonyo',
      'desc_farmer': 'Nibii & Shikpɔŋ He Ŋaawo',
      'role_fisherman': 'Woleianyo',
      'desc_fisherman': 'Ŋshɔ & Nshɔkɛɛ He Saji',
      'role_commuter': 'Gbalafonyo',
      'desc_commuter': 'Gbɛjegbɛ & Nyu He Wɔsɛɛ',
      'role_general': 'Mɛi Fɛɛ',
      'desc_general': 'Da Nii Amaniɛbɔɔ',

      // Options (Farmer)
      'Cocoa': 'Kookoo',
      'Maize': 'Abelɛ',
      'Cassava': 'Duade',
      'Yam': 'Yɛlɛ',
      'Vegetables': 'Niyenii',
      'Rice': 'Omo',

      // Options (Fisherman)
      'Canoe (Inshore)': 'Lele (Ŋshɔnaa)',
      'Deep Sea': 'Ŋshɔ Kwɔŋ',
      'Lagoon/River': 'Faa',
      'Fish Processor': 'Looloto',

      // Options (Commuter)
      'Trotro': 'Trotro',
      'Private Car': 'Mɔ ko tsɔne',
      'Motorbike (Okada)': 'Okada',
      'Pedestrian': 'Nane tsolɔ',

      // Options (General)
      'Outdoor Events': 'Kpo nɔ nifeemɔ',
      'Home Safety': 'Shia He Wɔsɛɛ',
      'Health': 'Gbɔmɔtso He Walamɔ',
    },
  };
}