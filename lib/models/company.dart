class Company {
  final int? id;
  final String name;
  final String subtitle;
  final String managerName;
  final String phone;
  final String countryCode;
  final String logoPath; // Chemin local de l'image (ex: /app/data/.../logo.png)
  final String headerImage1; // Première image d'entête pour le PDF
  final String headerImage2; // Deuxième image d'entête pour le PDF

  Company({
    this.id,
    required this.name,
    required this.subtitle,
    required this.managerName,
    required this.phone,
    required this.countryCode,
    required this.logoPath,
    required this.headerImage1,
    required this.headerImage2,
  });

  // Convertit le modèle en Map pour l'insérer dans SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'subtitle': subtitle,
      'managerName': managerName,
      'phone': phone,
      'countryCode': countryCode,
      'logoPath': logoPath,
      'headerImage1': headerImage1,
      'headerImage2': headerImage2,
    };
  }

  // Crée un modèle à partir d'une Map (lecture depuis SQLite)
  factory Company.fromMap(Map<String, dynamic> map) {
    return Company(
      id: map['id'],
      name: map['name'],
      subtitle: map['subtitle'],
      managerName: map['managerName'],
      phone: map['phone'],
      countryCode: map['countryCode'],
      logoPath: map['logoPath'],
      headerImage1: map['headerImage1'],
      headerImage2: map['headerImage2'],
    );
  }
}
