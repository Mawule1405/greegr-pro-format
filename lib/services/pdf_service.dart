import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/facture.dart';
import '../models/client.dart';
import '../models/company.dart';
import '../services/company_service.dart'; // Import de ton service

class PdfService {
  static const PdfColor geegrGold = PdfColor.fromInt(0xFFE2B04E);
  static final CompanyService _companyService = CompanyService();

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

    final directory = await getTemporaryDirectory();
    final filePath = '${directory.path}/Facture_${facture.number}.pdf';
    final file = File(filePath);
    await file.writeAsBytes(pdfBytes);

    // On récupère le nom pour le message de partage
    final company = await _companyService.getCompanyProfile();
    final companyName = company?.name ?? "G.E.E.G.R";

    await Share.shareXFiles(
      [XFile(filePath)],
      text:
          'Veuillez trouver ci-joint la facture N° ${facture.number} - $companyName',
      subject: 'Facture $companyName',
    );
  }

  static Future<Uint8List> _genererDocumentPdf(
      Facture facture, Client client, List<dynamic> lignes) async {
    final pdf = pw.Document();
    final Company? company = await _companyService.getCompanyProfile();

    final font = pw.Font.helvetica();
    final fontBold = pw.Font.helveticaBold();
    final fontItalic = pw.Font.helveticaOblique();

    pw.MemoryImage? logoImageG;
    pw.MemoryImage? logoImageD;
    pw.MemoryImage? watermarkImage;

    if (company != null) {
      if (company.headerImage1.isNotEmpty) {
        logoImageG =
            pw.MemoryImage(File(company.headerImage1).readAsBytesSync());
        // On utilise l'image 1 comme filigrane par défaut
        watermarkImage = logoImageG;
      }
      if (company.headerImage2.isNotEmpty) {
        logoImageD =
            pw.MemoryImage(File(company.headerImage2).readAsBytesSync());
      }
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
        // --- AJOUT DU FILIGRANE ICI ---
        footer: (context) => _buildFooter(company),
        header: (context) => _buildHeader(logoImageG, logoImageD, company),
        build: (context) {
          return [
            pw.FullPage(
              ignoreMargins: true,
              child: pw.Stack(
                children: [
                  if (watermarkImage != null)
                    pw.Center(
                      child: pw.Opacity(
                        opacity: 0.1, // Très léger pour ne pas masquer le texte
                        child: pw.Image(watermarkImage, width: 400),
                      ),
                    ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      _buildInfosEntete(facture, client, company),
                      pw.SizedBox(height: 20),
                      _buildTableau(lignes),
                      _buildRecapitulatif(facture),
                      pw.SizedBox(height: 30),
                      _buildTotalLettres(facture),
                      pw.SizedBox(height: 50),
                      _buildSignature(company),
                    ],
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }
  // --- WIDGETS PDF MIS À JOUR AVEC LES DONNÉES DYNAMIQUES ---

  static pw.Widget _buildHeader(
      pw.MemoryImage? logoG, pw.MemoryImage? logoD, Company? company) {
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
                  pw.Text(company?.name ?? "ENTREPRISE",
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                          fontSize: 28,
                          fontWeight: pw.FontWeight.bold,
                          color: geegrGold)),
                  pw.Text(company?.subtitle ?? "VOTRE SLOGAN ICI",
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                          fontSize: 9, fontWeight: pw.FontWeight.bold)),
                  pw.Text("Tél : ${company?.phone ?? ''}",
                      style: const pw.TextStyle(fontSize: 10)),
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

  static pw.Widget _buildInfosEntete(
      Facture facture, Client client, Company? company) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 10),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
              "Le ${facture.date.day}/${facture.date.month}/${facture.date.year}"),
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
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      headers: ['QTE', 'DESIGNATION', 'Prix U.', 'Prix T.'],
      data: lignes.map((l) {
        final qte = double.tryParse(l.qteController.text) ?? 0;
        final pu = double.tryParse(l.prixUController.text) ?? 0;
        return [
          l.qteController.text,
          l.designationController.text,
          l.prixUController.text,
          "${(qte * pu).toInt()}"
        ];
      }).toList(),
    );
  }

  static pw.Widget _buildRecapitulatif(Facture facture) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.SizedBox(
        width: 215,
        child: pw.Table(
          border: pw.TableBorder.all(),
          children: [
            _buildRecapRow("TOTAL ACHAT", "${facture.totalAchat.toInt()} FCFA"),
            _buildRecapRow(
                "MAIN D'OEUVRE", "${facture.mainDoeuvre.toInt()} FCFA"),
            _buildRecapRow(
                "TOTAL GENERAL", "${facture.montantTotalFinal.toInt()} FCFA",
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

  static pw.Widget _buildSignature(Company? company) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Column(children: [
        pw.Text("Le Responsable",
            style: pw.TextStyle(decoration: pw.TextDecoration.underline)),
        pw.SizedBox(height: 40),
        pw.Text(company?.managerName ?? "Signature",
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
      ]),
    );
  }

  static pw.Widget _buildFooter(Company? company) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Text('Imprimé via ${company?.name ?? "System"} Pro',
          style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey)),
    );
  }

  static String _nombreEnLettres(int n) {
    // Ta fonction de conversion habituelle...
    return n.toString();
  }
}
