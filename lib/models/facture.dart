class Facture {
  final String id;
  final String number; // Ex: FAC-2024-001
  String title;
  DateTime date;
  double totalAchat; // Somme des lignes d'achats
  double mainDoeuvre;
  String clientId;

  Facture({
    required this.id,
    required this.number,
    required this.title,
    required this.date,
    required this.totalAchat,
    required this.mainDoeuvre,
    required this.clientId,
  });

  // Calcul du montant total TTC (Total Achats + Main d'œuvre)
  double get montantTotalFinal => totalAchat + mainDoeuvre;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'number': number,
      'title': title,
      'date': date.toIso8601String(), // SQLite préfère le format ISO8601
      'totalAchat': totalAchat,
      'mainDoeuvre': mainDoeuvre,
      'clientId': clientId,
    };
  }

  factory Facture.fromMap(Map<String, dynamic> map) {
    return Facture(
      id: map['id'],
      number: map['number'],
      title: map['title'],
      date: DateTime.parse(map['date']),
      totalAchat: map['totalAchat'],
      mainDoeuvre: map['mainDoeuvre'],
      clientId: map['clientId'],
    );
  }
}
