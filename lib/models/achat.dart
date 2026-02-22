class Achat {
  final String id;
  final int quantite;
  final double prixUnitaire;
  final String factureId;
  final String articleId;

  Achat({
    required this.id,
    required this.quantite,
    required this.prixUnitaire,
    required this.factureId,
    required this.articleId,
  });

  // Calcul du montant total pour cette ligne
  double get totalLigne => quantite * prixUnitaire;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'quantite': quantite,
      'prixUnitaire': prixUnitaire,
      'factureId': factureId,
      'articleId': articleId,
    };
  }

  // Crée un objet depuis un Map SQL
  factory Achat.fromMap(Map<String, dynamic> map) {
    return Achat(
      id: map['id'],
      quantite: map['quantite'],
      prixUnitaire: map['prixUnitaire'],
      factureId: map['factureId'],
      articleId: map['articleId'],
    );
  }
}