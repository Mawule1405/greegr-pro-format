import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart'; // Pour rootBundle
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/facture.dart';
import '../models/client.dart';

class PdfService {
  static const PdfColor geegrGold = PdfColor.fromInt(0xFFE2B04E);

  static Future<void> genererEtAfficherPdf(
      Facture facture, Client client, List<dynamic> lignes) async {
    final Uint8List bytes = await _genererDocumentPdf(facture, client, lignes);
    await Printing.layoutPdf(
        onLayout: (format) => bytes, name: 'Facture_${facture.number}.pdf');
  }

  static Future<void> genererEtEnvoyerPdf(
      Facture facture, Client client, List<dynamic> lignes) async {
    final Uint8List pdfBytes =
        await _genererDocumentPdf(facture, client, lignes);

    // Sauvegarde temporaire pour le partage
    final directory = await getTemporaryDirectory();
    final filePath = '${directory.path}/Facture_${facture.number}.pdf';
    final file = File(filePath);
    await file.writeAsBytes(pdfBytes);

    // Partage
    await Share.shareXFiles(
      [XFile(filePath)],
      text:
          'Veuillez trouver ci-joint la facture N° ${facture.number} - G.E.E.G.R.',
      subject: 'Facture G.E.E.G.R',
    );
  }

  static Future<Uint8List> _genererDocumentPdf(
      Facture facture, Client client, List<dynamic> lignes) async {
    final pdf = pw.Document();

    // 1. Chargement des polices standards (Évite les erreurs de réseau)
    final font = pw.Font.helvetica();
    final fontBold = pw.Font.helveticaBold();
    final fontItalic = pw.Font.helveticaOblique();

    // 2. Chargement des Logos
    pw.MemoryImage? logoImageG;
    pw.MemoryImage? logoImageD;
    try {
      final ByteData bytes1 =
          await rootBundle.load('assets/images/coffret.png');
      logoImageG = pw.MemoryImage(bytes1.buffer.asUint8List());
      final ByteData bytes2 = await rootBundle.load('assets/images/moteur.png');
      logoImageD = pw.MemoryImage(bytes2.buffer.asUint8List());
    } catch (e) {
      print("Erreur : Logos non trouvé - $e");
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(
          base: font,
          bold: fontBold,
          italic: fontItalic,
        ),
        header: (context) => _buildHeader(logoImageG, logoImageD),
        footer: (context) => _buildFooter(),
        build: (context) => [
          _buildInfosEntete(facture, client),
          pw.SizedBox(height: 20),
          _buildTableau(lignes),
          _buildRecapitulatif(facture),
          pw.SizedBox(height: 30),
          _buildTotalLettres(facture),
          pw.SizedBox(height: 50),
          _buildSignature(),
        ],
      ),
    );

    return pdf.save();
  }

  // --- COMPOSANTS FACTORISÉS (WIDGETS PDF) ---

  static pw.Widget _buildHeader(pw.MemoryImage? logoG, pw.MemoryImage? logoD) {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.SizedBox(
                width: 70,
                height: 70,
                child: logoG != null ? pw.Image(logoG) : pw.PdfLogo()),
            pw.Expanded(
              child: pw.Column(
                children: [
                  pw.Text("G.E.E.G.R",
                      style: pw.TextStyle(
                          fontSize: 35,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.amber800)),
                  pw.Text(
                      "GROUPE D'EXPERTISE EN ELECTRICITE GENERALE ET REBOBINAGE",
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.Text(
                      "Lomé - TOGO | Tél : (+228) 98 05 29 94 / 93 66 96 53",
                      style: pw.TextStyle(fontSize: 10)),
                ],
              ),
            ),
            pw.SizedBox(
                width: 70,
                height: 70,
                child: logoD != null ? pw.Image(logoD) : pw.PdfLogo()),
          ],
        ),
        pw.SizedBox(height: 5),
        pw.Divider(thickness: 1.5, color: PdfColors.black),
      ],
    );
  }

  static pw.Widget _buildInfosEntete(Facture facture, Client client) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 10),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
              "Lomé, le ${facture.date.day}/${facture.date.month}/${facture.date.year}"),
        ),
        pw.SizedBox(height: 20),
        pw.Center(
          child: pw.Text("FACTURE N° ${facture.number}",
              style:
                  pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
        ),
        pw.SizedBox(height: 15),
        pw.Text("Doit : ${client.name}",
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
        pw.RichText(
          text: pw.TextSpan(children: [
            pw.TextSpan(
                text: "Travaux : ",
                style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    decoration: pw.TextDecoration.underline)),
            pw.TextSpan(
                text: facture.title,
                style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
          ]),
        ),
      ],
    );
  }

  static pw.Widget _buildTableau(List<dynamic> lignes) {
    return pw.TableHelper.fromTextArray(
      border: pw.TableBorder.all(),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      cellStyle: pw.TextStyle(fontSize: 9),
      headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
      headers: ['QTE', 'DESIGNATION', 'Prix U.', 'Prix T.'],
      data: lignes.map((l) {
        final qte = double.tryParse(l.qteController.text) ?? 0;
        final pu = double.tryParse(l.prixUController.text) ?? 0;
        return [
          l.qteController.text,
          l.designationController.text,
          l.prixUController.text,
          "${qte * pu}"
        ];
      }).toList(),
    );
  }

  static pw.Widget _buildRecapitulatif(Facture facture) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 215,
        child: pw.Table(
          border: pw.TableBorder.all(),
          children: [
            _buildRecapRow("TOTAL ACHAT", "${facture.totalAchat} FCFA"),
            _buildRecapRow("MAIN D'OEUVRE", "${facture.mainDoeuvre} FCFA"),
            _buildRecapRow("TOTAL GENERAL", "${facture.montantTotalFinal} FCFA",
                bold: true),
          ],
        ),
      ),
    );
  }

  static pw.TableRow _buildRecapRow(String label, String value,
      {bool bold = false}) {
    final style = pw.TextStyle(
        fontSize: 9,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal);
    return pw.TableRow(children: [
      pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(label, style: style)),
      pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(value, style: style, textAlign: pw.TextAlign.right)),
    ]);
  }

  static pw.Widget _buildTotalLettres(Facture facture) {
    return pw
        .Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Text("Arrêtée la présente facture pro-forma à la somme de :",
          style: pw.TextStyle(fontStyle: pw.FontStyle.italic, fontSize: 10)),
      pw.Text(
          "${_nombreEnLettres(facture.montantTotalFinal.toInt())} (${facture.montantTotalFinal.toInt()}) Francs CFA",
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
    ]);
  }

  static pw.Widget _buildSignature() {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Column(children: [
        pw.Text("Electrotechnicien",
            style: pw.TextStyle(decoration: pw.TextDecoration.underline)),
        pw.SizedBox(height: 40),
        pw.Text("Kodjo HELOU",
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
      ]),
    );
  }

  static pw.Widget _buildFooter() {
    final now = DateTime.now();
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Text(
          'Imprimé le ${now.day}/${now.month}/${now.year} - GEEGR Pro System',
          style: pw.TextStyle(fontSize: 7, color: PdfColors.grey)),
    );
  }

  static String _nombreEnLettres(int n) {
    if (n == 0) return "Zéro";
    var unites = [
      "",
      "Un",
      "Deux",
      "Trois",
      "Quatre",
      "Cinq",
      "Six",
      "Sept",
      "Huit",
      "Neuf"
    ];
    var dixAdixneuf = [
      "Dix",
      "Onze",
      "Douze",
      "Treize",
      "Quatorze",
      "Quinze",
      "Seize",
      "Dix-sept",
      "Dix-huit",
      "Dix-neuf"
    ];
    var dizaines = [
      "",
      "",
      "Vingt",
      "Trente",
      "Quarante",
      "Cinquante",
      "Soixante",
      "Soixante-dix",
      "Quatre-vingt",
      "Quatre-vingt-dix"
    ];

    if (n < 10) return unites[n];
    if (n < 20) return dixAdixneuf[n - 10];
    if (n < 100) {
      int d = n ~/ 10;
      int u = n % 10;
      if (u == 0) return dizaines[d];
      if (u == 1 && d < 8) return "${dizaines[d]}-et-un";
      return "${dizaines[d]}-${unites[u]}";
    }
    if (n < 1000) {
      int c = n ~/ 100;
      int r = n % 100;
      String s = (c == 1) ? "Cent" : "${unites[c]} Cent";
      if (r == 0) return s;
      return "$s ${_nombreEnLettres(r)}";
    }
    if (n < 1000000) {
      int m = n ~/ 1000;
      int r = n % 1000;
      String s = (m == 1) ? "Mille" : "${_nombreEnLettres(m)} Mille";
      if (r == 0) return s;
      return "$s ${_nombreEnLettres(r)}";
    }
    return n.toString();
  }
}
