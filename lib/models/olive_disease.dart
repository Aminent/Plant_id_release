class OliveDisease {
  final String name;
  final String scientificName;
  final List<String> aliases;
  final String description;
  final List<String> symptoms;
  final List<String> treatments;
  final List<String> prevention;
  final String severity; // 'faible' | 'modérée' | 'élevée'
  final String type;     // 'fongique' | 'bactérienne' | 'insecte' | 'abiotique'

  const OliveDisease({
    required this.name,
    required this.scientificName,
    required this.aliases,
    required this.description,
    required this.symptoms,
    required this.treatments,
    required this.prevention,
    required this.severity,
    required this.type,
  });
}

const List<OliveDisease> kOliveDiseases = [
  OliveDisease(
    name: "Œil de paon",
    scientificName: "Spilocaea oleagina",
    aliases: ['spilocaea', 'cycloconium', 'peacock', 'leaf spot', 'tache'],
    description:
        "La maladie fongique la plus répandue de l'olivier au Maroc. Elle provoque des taches circulaires sur les feuilles et entraîne une défoliation importante en cas d'attaque sévère.",
    symptoms: [
      "Taches circulaires brun-verdâtre sur la face supérieure des feuilles",
      "Halo jaune autour des taches",
      "Chute prématurée des feuilles (défoliation)",
      "Apparition préférentielle en automne/hiver sous temps humide",
    ],
    treatments: [
      "Application de fongicides cupriques (bouillie bordelaise) après les pluies",
      "Traitement à base de captane ou de mancozèbe",
      "Pulvérisation de strobilurines en cas d'attaque sévère",
    ],
    prevention: [
      "Tailler pour aérer la frondaison et réduire l'humidité",
      "Ramasser et détruire les feuilles tombées",
      "Traitement préventif au cuivre en automne avant les pluies",
    ],
    severity: 'élevée',
    type: 'fongique',
  ),
  OliveDisease(
    name: "Anthracnose",
    scientificName: "Colletotrichum acutatum / C. gloeosporioides",
    aliases: ['colletotrichum', 'anthracnose', 'fruit rot', 'pourriture'],
    description:
        "Maladie fongique affectant principalement les fruits. Très destructrice lors des années humides, elle peut compromettre toute la récolte et réduire la qualité de l'huile.",
    symptoms: [
      "Taches brunes déprimées sur les olives (fruits)",
      "Pourriture molle des fruits avec sporulation rosée au centre",
      "Chute prématurée des olives avant maturité",
      "Huile extraite de mauvaise qualité (acidité élevée)",
    ],
    treatments: [
      "Fongicides à base de cuivre appliqués en septembre-octobre",
      "Traitement au Switch (cyprodinil + fludioxonil) avant la récolte",
      "Récolte rapide dès les premiers signes pour limiter les pertes",
    ],
    prevention: [
      "Choisir des variétés moins sensibles",
      "Éviter les blessures sur les fruits lors de la récolte",
      "Traitement préventif cuivrique en début de véraison",
    ],
    severity: 'élevée',
    type: 'fongique',
  ),
  OliveDisease(
    name: "Verticilliose",
    scientificName: "Verticillium dahliae",
    aliases: ['verticillium', 'verticilliose', 'wilt', 'flétrissement'],
    description:
        "Champignon tellurique persistent des décennies dans le sol. Particulièrement dangereux car il n'existe pas de traitement curatif efficace une fois l'arbre infecté.",
    symptoms: [
      "Flétrissement subit d'une ou plusieurs branches (apoplexie)",
      "Feuilles qui restent accrochées après leur mort (couleur bronze)",
      "Noircissement des vaisseaux sous l'écorce des rameaux atteints",
      "Mort progressive de l'arbre par apex",
    ],
    treatments: [
      "Aucun traitement curatif disponible",
      "Élimination et destruction des parties atteintes par brûlage",
      "Désinfection des outils de taille à l'eau de javel",
    ],
    prevention: [
      "Éviter les plantations après des cultures sensibles (tomate, coton, pomme de terre)",
      "Utiliser des plants greffés sur porte-greffe résistant",
      "Améliorer le drainage du sol et éviter les blessures racinaires",
    ],
    severity: 'élevée',
    type: 'fongique',
  ),
  OliveDisease(
    name: "Tuberculose bactérienne",
    scientificName: "Pseudomonas savastanoi pv. savastanoi",
    aliases: ['pseudomonas', 'tuberculose', 'olive knot', 'galle', 'tumor', 'tumeur'],
    description:
        "Maladie bactérienne provoquant des galles (excroissances) caractéristiques sur les rameaux, le tronc et les feuilles. Favorisée par les blessures de taille et les gelées.",
    symptoms: [
      "Galles spongieuses brun-verdâtre sur les rameaux et le tronc",
      "Excroissances irrégulières aux points de blessure ou aux nœuds foliaires",
      "Rabougrissement et dessèchement des rameaux atteints",
      "Déformation des jeunes pousses",
    ],
    treatments: [
      "Élimination des parties atteintes par taille sévère",
      "Application de cuivre sur les plaies de taille immédiatement",
      "Traitement antibactérien à base de streptomycine (selon réglementation locale)",
    ],
    prevention: [
      "Désinfecter les outils de taille entre chaque arbre",
      "Éviter de tailler par temps humide ou juste avant les pluies",
      "Protéger les plaies de taille avec mastic fongicide",
    ],
    severity: 'modérée',
    type: 'bactérienne',
  ),
  OliveDisease(
    name: "Fumagine",
    scientificName: "Capnodium oleophilum / Fumago vagans",
    aliases: ['fumagine', 'sooty mold', 'fumago', 'noir', 'black'],
    description:
        "Dépôt de champignons noirs sur les feuilles et fruits, se développant sur le miellat excrété par les cochenilles et pucerons. Réduit la photosynthèse et la qualité visuelle des olives.",
    symptoms: [
      "Dépôt noir fuligineux sur les feuilles et les fruits",
      "Couche qui s'enlève facilement au doigt (contrairement à une vraie nécrose)",
      "Ralentissement de la croissance par réduction de la photosynthèse",
      "Présence quasi systématique de cochenilles ou pucerons associés",
    ],
    treatments: [
      "Traiter en priorité les insectes causaux (cochenilles, pucerons)",
      "Huile blanche + insecticide pour éliminer les ravageurs",
      "Lavage au savon noir si infestation légère",
    ],
    prevention: [
      "Contrôle régulier des populations de cochenilles et pucerons",
      "Taille pour améliorer la ventilation et réduire l'humidité",
      "Favoriser les auxiliaires naturels (coccinelles, parasitoïdes)",
    ],
    severity: 'faible',
    type: 'fongique',
  ),
  OliveDisease(
    name: "Mouche de l'olivier",
    scientificName: "Bactrocera oleae",
    aliases: ['bactrocera', 'mouche', 'fly', 'dacus', 'olive fly', 'larve'],
    description:
        "Le ravageur le plus économiquement important de l'olivier au Maroc. La larve se développe à l'intérieur de l'olive et provoque des pertes considérables en quantité et qualité d'huile.",
    symptoms: [
      "Petite piqûre d'entrée sur l'olive (point marron)",
      "Galeries visibles en coupant l'olive — présence de larves blanchâtres",
      "Pourriture secondaire de l'olive autour de la galerie",
      "Chute prématurée des olives piquées",
    ],
    treatments: [
      "Pièges à phéromones pour le suivi des populations adultes",
      "Traitement insecticide à base de spinosad ou deltaméthrine sur seuil",
      "Kaolin (argile) en poudrage pour dissuader la ponte",
      "Récolte précoce pour réduire les dégâts sur les fruits",
    ],
    prevention: [
      "Surveiller les populations avec pièges McPhail dès juillet",
      "Ramasser et détruire les olives tombées (gîtes larvaires)",
      "Encourager les prédateurs naturels (parasitoïdes, oiseaux)",
    ],
    severity: 'élevée',
    type: 'insecte',
  ),
  OliveDisease(
    name: "Teigne de l'olivier",
    scientificName: "Prays oleae",
    aliases: ['prays', 'teigne', 'moth', 'carpophage', 'phyllophage', 'anthophage'],
    description:
        "Lépidoptère dont les larves attaquent successivement les feuilles, les fleurs et les fruits selon les générations. La génération carpophage (fruits) est la plus dommageable.",
    symptoms: [
      "Génération phyllophage : mines serpentiformes dans les feuilles",
      "Génération anthophage : fleurs desséchées liées par des fils de soie",
      "Génération carpophage : noyau rongé, chute des jeunes olives",
      "Présence de petits papillons gris-blanc sur les feuilles",
    ],
    treatments: [
      "Bacillus thuringiensis (Bt) contre les jeunes larves",
      "Insecticides de synthèse (pyréthrines) sur seuil économique",
      "Pièges à phéromones pour capturer les adultes mâles",
    ],
    prevention: [
      "Pièges à phéromones pour le suivi et le piégeage de masse",
      "Taille pour réduire la surface foliaire et l'habitat larvaire",
      "Favoriser les auxiliaires (Ageniaspis fuscicollis, parasitoïde naturel)",
    ],
    severity: 'modérée',
    type: 'insecte',
  ),
];
