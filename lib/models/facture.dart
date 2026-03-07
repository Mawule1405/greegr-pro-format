class Facture {
  final String id;
  String number; // On retire 'final' car le numéro peut changer lors d'une conversion
  String title;
  DateTime date;
  double totalAchat;
  double mainDoeuvre;
  String clientId;
  String status;
  bool isProforma; // La nouvelle propriété pour séparer les devis

  Facture({
    required this.id,
    required this.number,
    required this.title,
    required this.date,
    required this.totalAchat,
    required this.mainDoeuvre,
    required this.clientId,
    this.status = "Brouillon",
    this.isProforma = false, // Par défaut, c'est une facture réelle
  });

  /// Calcul du montant total
  double get montantTotalFinal => totalAchat + mainDoeuvre;

  /// Conversion vers Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'number': number,
      'title': title,
      'date': date.toIso8601String(),
      'totalAchat': totalAchat,
      'mainDoeuvre': mainDoeuvre,
      'clientId': clientId,
      'status': status,
      'isProforma': isProforma ? 1 : 0, // SQLite stocke les booléens en 0/1
    };
  }

  /// Création depuis Map (Base de données)
  factory Facture.fromMap(Map<String, dynamic> map) {
    return Facture(
      id: map['id'],
      number: map['number'],
      title: map['title'],
      date: DateTime.parse(map['date']),
      totalAchat: (map['totalAchat'] as num).toDouble(),
      mainDoeuvre: (map['mainDoeuvre'] as num).toDouble(),
      clientId: map['clientId'],
      status: map['status'] ?? "Brouillon",
      isProforma: map['isProforma'] == 1, // On reconvertit l'entier en booléen
    );
  }
}