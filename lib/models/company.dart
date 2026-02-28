class Company {
  final int? id;
  final String name;
  final String subtitle;
  final String description; // Nouvelle description
  final String managerName;
  final String phone;
  final String countryCode;
  final String address;
  final String logoPath;
  final String signaturePath; // Nouveau champ pour la signature
  final String headerImage1;
  final String headerImage2;

  // Nouveaux champs de couleurs (Stockés en format Hex String ex: "#FFFFFF")
  final String primaryColor; // Couleur pour le nom de l'entreprise
  final String secondaryColor; // Couleur pour l'entête du tableau

  Company({
    this.id,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.managerName,
    required this.phone,
    required this.countryCode,
    required this.logoPath,
    required this.address,
    required this.signaturePath,
    required this.headerImage1,
    required this.headerImage2,
    required this.primaryColor,
    required this.secondaryColor,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'subtitle': subtitle,
      'description': description,
      'managerName': managerName,
      'phone': phone,
      'address':address,
      'countryCode': countryCode,
      'logoPath': logoPath,
      'signaturePath': signaturePath,
      'headerImage1': headerImage1,
      'headerImage2': headerImage2,
      'primaryColor': primaryColor,
      'secondaryColor': secondaryColor,
    };
  }

  factory Company.fromMap(Map<String, dynamic> map) {
    return Company(
      id: map['id']?? "",
      name: map['name']?? "",
      subtitle: map['subtitle']?? "",
      description: map['description'] ?? "",
      managerName: map['managerName']?? "",
      phone: map['phone']?? "",
      address: map['address']?? "",
      countryCode: map['countryCode'],
      logoPath: map['logoPath'],
      signaturePath: map['signaturePath'] ?? "",
      headerImage1: map['headerImage1']?? "",
      headerImage2: map['headerImage2']?? "",
      primaryColor: map['primaryColor'] ?? "#000000",
      secondaryColor: map['secondaryColor'] ?? "#6F767D",
    );
  }
}
