class AppSettings {
  final int id;
  final String currency;      
  final String language;      
  final bool applyTva;        
  final double tvaRate;       
  final bool useDecimals;     
  final String footerMessage; 

  // --- Nouveaux champs pour la numérotation ---
  final String invoicePrefix; // Par défaut "FAC-"
  final int nextInvoiceNumber; // Par défaut 1
  final int numberPadding;     // Par défaut 3 (pour 001, 002...)

  AppSettings({
    this.id = 1,
    this.currency = "FCFA",
    this.language = "Français",
    this.applyTva = false,
    this.tvaRate = 18.0,
    this.useDecimals = false,
    this.footerMessage = "Merci de votre confiance.",
    this.invoicePrefix = "FAC-",
    this.nextInvoiceNumber = 1,
    this.numberPadding = 3,
  });

  // --- Méthode pour générer le prochain numéro de facture ---
  String get formattedInvoiceNumber {
    String numStr = nextInvoiceNumber.toString().padLeft(numberPadding, '0');
    return "$invoicePrefix${DateTime.now().year}-$numStr";
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'currency': currency,
      'language': language,
      'applyTva': applyTva ? 1 : 0,
      'tvaRate': tvaRate,
      'useDecimals': useDecimals ? 1 : 0,
      'footerMessage': footerMessage,
      'invoicePrefix': invoicePrefix,
      'nextInvoiceNumber': nextInvoiceNumber,
      'numberPadding': numberPadding,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      id: map['id'] ?? 1,
      currency: map['currency'] ?? "FCFA",
      language: map['language'] ?? "Français",
      applyTva: map['applyTva'] == 1,
      tvaRate: map['tvaRate']?.toDouble() ?? 18.0,
      useDecimals: map['useDecimals'] == 1,
      footerMessage: map['footerMessage'] ?? "Merci de votre confiance.",
      invoicePrefix: map['invoicePrefix'] ?? "FAC-",
      nextInvoiceNumber: map['nextInvoiceNumber'] ?? 1,
      numberPadding: map['numberPadding'] ?? 3,
    );
  }
}