class Article {
  final String id;
  final String designation;
  final double prixUnitaire;

  Article({
    required this.id,
    required this.designation,
    required this.prixUnitaire,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 
    'designation': designation, 
    'prixUnitaire': prixUnitaire
  };

  factory Article.fromMap(Map<String, dynamic> map) => Article(
    id: map['id'],
    designation: map['designation'],
    prixUnitaire: map['prixUnitaire'],
  );
}