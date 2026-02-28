import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:taurus_pro_format/themes/app_colors.dart';
import '../models/facture.dart';
import '../models/client.dart';
import '../models/company.dart';
import '../services/company_service.dart';
import 'security_service.dart';

class PdfService {
  static final CompanyService _companyService = CompanyService();

  static Future<void> genererEtAfficherPdf(
      Facture facture, Client client, List<dynamic> lignes) async {
    final Uint8List bytes = await _genererDocumentPdf(facture, client, lignes);
    await Printing.layoutPdf(
        onLayout: (format) => bytes, name: 'Facture_${facture.number}.pdf');
  }

// --- 2. ENVOI / PARTAGE (La fonction manquante) ---
static Future<void> genererEtEnvoyerPdf(Facture facture, Client client, List<dynamic> lignes) async {
    // Génération des bytes du PDF
    final Uint8List pdfBytes = await _genererDocumentPdf(facture, client, lignes);

    // Enregistrement temporaire pour le partage
    final directory = await getTemporaryDirectory();
    final filePath = '${directory.path}/Facture_${facture.number}.pdf';
    final file = File(filePath);
    await file.writeAsBytes(pdfBytes);

    final company = await _companyService.getCompanyProfile();
    
    // Déclenchement du menu de partage natif
    await Share.shareXFiles(
      [XFile(filePath)],
      text: 'Veuillez trouver ci-joint la facture N° ${facture.number} de ${company?.name ?? "notre établissement"}.',
      subject: 'Facture ${facture.number} - ${company?.name ?? ""}',
    );
  }

  static String _genererSignature(String data, String userKey) {
    const String salt = "TAURUS_PRO_SECURE_2026";
    final bytes = utf8.encode(data + userKey + salt);
    return sha256.convert(bytes).toString().substring(0, 16);
  }

  static Future<Uint8List> _genererDocumentPdf(
      Facture facture, Client client, List<dynamic> lignes) async {
    final pdf = pw.Document();
    final Company? company = await _companyService.getCompanyProfile();
    final String userKey = await SecurityService.getOrCreateUserKey();

    // Couleurs de la compagnie
    final PdfColor pColor =
        AppColors.parseHexColor(company?.primaryColor ?? "#000000");
    final PdfColor sColor =
        AppColors.parseHexColor(company?.secondaryColor ?? "#6F767D");

    // Données QR Code
    final String rawData =
        "${facture.number}|${facture.montantTotalFinal.toInt()}";
    final String sig = _genererSignature(rawData, userKey);
    final String qrData = "$rawData|$userKey|$sig";

    // Chargement des images avec vérification d'existence
    pw.MemoryImage? imgG, imgD, logoFiligrane, signImg;
    if (company != null) {
      if (company.headerImage1.isNotEmpty &&
          File(company.headerImage1).existsSync()) {
        imgG = pw.MemoryImage(File(company.headerImage1).readAsBytesSync());
      }
      if (company.headerImage2.isNotEmpty &&
          File(company.headerImage2).existsSync()) {
        imgD = pw.MemoryImage(File(company.headerImage2).readAsBytesSync());
      }
      if (company.logoPath.isNotEmpty && File(company.logoPath).existsSync()) {
        logoFiligrane =
            pw.MemoryImage(File(company.logoPath).readAsBytesSync());
      }
      if (company.signaturePath.isNotEmpty &&
          File(company.signaturePath).existsSync()) {
        signImg = pw.MemoryImage(File(company.signaturePath).readAsBytesSync());
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(35),
        header: (context) => _buildHeader(imgG, imgD, company, pColor),
        footer: (context) => _buildFooter(context),
        build: (context) => [
          pw.Stack(
            children: [
              // 1. Logo en Filigrane (Au centre)
              if (logoFiligrane != null)
                pw.Center(
                  child: pw.Opacity(
                      opacity: 0.3,
                      child: pw.Image(logoFiligrane, width: 320)),
                ),

              // 2. Corps de la facture
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _buildInfosEntete(facture, client),
                  pw.SizedBox(height: 20),
                  _buildTableau(lignes, sColor),
                  pw.SizedBox(height: 20),
                  _buildRecapitulatif(facture),
                  pw.SizedBox(height: 30),
                  _buildTotalLettres(facture),
                  pw.SizedBox(height: 60),

                  // 3. Zone Bas de Page (QR Gauche | Signature Droite)
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.BarcodeWidget(
                            barcode: pw.Barcode.qrCode(),
                            data: qrData,
                            width: 70,
                            height: 70,
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text("Scanner pour vérifier",
                              style: const pw.TextStyle(fontSize: 6)),
                        ],
                      ),
                      _buildSignatureZone(company, signImg),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    return pdf.save();
  }

  static pw.Widget _buildHeader(
      pw.MemoryImage? g, pw.MemoryImage? d, Company? c, PdfColor color) {
    return pw.Column(children: [
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.SizedBox(
            width: 75,
            height: 75,
            child: g != null ? pw.Image(g) : pw.SizedBox()),
        pw.Expanded(
            child: pw.Column(children: [
          pw.Text(c?.name ?? "ENTREPRISE",
              style: pw.TextStyle(
                  fontSize: 22, fontWeight: pw.FontWeight.bold, color: color)),
          pw.Text(c?.subtitle ?? "",
              style: pw.TextStyle(fontSize: 9, fontStyle: pw.FontStyle.italic)),
          pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 2),
              child: pw.Text(c?.description ?? "",
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(fontSize: 8))),
          pw.Text(c?.address ?? "", style: const pw.TextStyle(fontSize: 9)),
          pw.Text("Tél: ${c?.phone ?? ''}",
              style: const pw.TextStyle(fontSize: 9)),
        ])),
        pw.SizedBox(
            width: 75,
            height: 75,
            child: d != null ? pw.Image(d) : pw.SizedBox()),
      ]),
      pw.SizedBox(height: 8),
      pw.Divider(thickness: 2, color: color),
    ]);
  }

  static pw.Widget _buildInfosEntete(Facture f, Client cl) {
    return pw
        .Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Align(
          alignment: pw.Alignment.centerRight,
          child:
              pw.Text("Date : ${f.date.day}/${f.date.month}/${f.date.year}")),
      pw.Center(
          child: pw.Text("FACTURE N° ${f.number}",
              style:
                  pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14))),
      pw.SizedBox(height: 15),
      pw.Text("Client : ${cl.name}",
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
      pw.Text("Objet : ${f.title}"),
    ]);
  }

  static pw.Widget _buildTableau(List<dynamic> lignes, PdfColor sColor) {
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(
          fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 10),
      headerDecoration: pw.BoxDecoration(color: sColor),
      headers: ['QTE', 'DESIGNATION', 'PRIX U.', 'TOTAL'],
      data: lignes.map((l) {
        final qte = double.tryParse(l.qteController.text) ?? 0;
        final pu = double.tryParse(l.prixUController.text) ?? 0;
        return [
          l.qteController.text,
          l.designationController.text,
          "${pu.toInt()}",
          "${(qte * pu).toInt()}"
        ];
      }).toList(),
    );
  }

  static pw.Widget _buildRecapitulatif(Facture f) {
    return pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.SizedBox(
            width: 200,
            child: pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400),
                children: [
                  _rowRecap("TOTAL ACHATS", "${f.totalAchat.toInt()} FCFA"),
                  _rowRecap("MAIN D'OEUVRE", "${f.mainDoeuvre.toInt()} FCFA"),
                  _rowRecap(
                      "TOTAL GÉNÉRAL", "${f.montantTotalFinal.toInt()} FCFA",
                      isBold: true),
                ])));
  }

  static pw.TableRow _rowRecap(String label, String value,
      {bool isBold = false}) {
    final style = pw.TextStyle(
        fontSize: 9,
        fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal);
    return pw.TableRow(children: [
      pw.Padding(
          padding: const pw.EdgeInsets.all(4),
          child: pw.Text(label, style: style)),
      pw.Padding(
          padding: const pw.EdgeInsets.all(4),
          child: pw.Text(value, style: style, textAlign: pw.TextAlign.right)),
    ]);
  }

  static pw.Widget _buildTotalLettres(Facture f) {
    final int montant = f.montantTotalFinal.toInt();
    return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text("Arrêtée la présente facture à la somme de :",
              style: pw.TextStyle(fontStyle: pw.FontStyle.italic, fontSize: 9)),
          pw.Text(
              "${_nombreEnLettres(montant).toUpperCase()} ($montant) FRANCS CFA",
              style:
                  pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
        ]);
  }

  static pw.Widget _buildSignatureZone(Company? c, pw.MemoryImage? signImg) {
    return pw.Column(children: [
      pw.Text("Le Responsable",
          style: pw.TextStyle(
              decoration: pw.TextDecoration.underline, fontSize: 10)),
      pw.SizedBox(height: 5),
      if (signImg != null)
        pw.Image(signImg, width: 100, height: 45)
      else
        pw.SizedBox(height: 45),
      pw.Text(c?.managerName ?? "",
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
    ]);
  }

  static pw.Widget _buildFooter(pw.Context context) {
    return pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text("Page ${context.pageNumber}/${context.pagesCount}",
            style: const pw.TextStyle(fontSize: 7)));
  }

  static String _nombreEnLettres(int n) {
  if (n == 0) return "zéro";

  final units = ["", "un", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf"];
  final teens = ["dix", "onze", "douze", "treize", "quatorze", "quinze", "seize"];
  final tens = ["", "dix", "vingt", "trente", "quarante", "cinquante", "soixante", "soixante-dix", "quatre-vingt", "quatre-vingt-dix"];

  String convertir(int i) {
    if (i < 10) return units[i];
    if (i < 17) return teens[i - 10];
    if (i < 20) return "dix-${units[i - 10]}";
    if (i < 70) {
      int u = i % 10;
      if (u == 0) return tens[i ~/ 10];
      if (u == 1) return "${tens[i ~/ 10]}-et-un";
      return "${tens[i ~/ 10]}-${units[u]}";
    }
    if (i < 80) {
      int u = i % 10;
      if (u == 1) return "soixante-et-onze";
      return "soixante-${convertir(10 + u)}";
    }
    if (i < 90) {
      int u = i % 10;
      if (u == 0) return "quatre-vingts";
      return "quatre-vingt-${units[u]}";
    }
    if (i < 100) {
      return "quatre-vingt-${convertir(10 + i % 10)}";
    }
    if (i < 1000) {
      int c = i ~/ 100;
      int r = i % 100;
      if (c == 1) return r == 0 ? "cent" : "cent ${convertir(r)}";
      return r == 0 ? "${units[c]} cents" : "${units[c]} cent ${convertir(r)}";
    }
    if (i < 1000000) {
      int m = i ~/ 1000;
      int r = i % 1000;
      String mStr = (m == 1) ? "mille" : "${convertir(m)} mille";
      return r == 0 ? mStr : "$mStr ${convertir(r)}";
    }
    if (i < 1000000000) {
      int mi = i ~/ 1000000;
      int r = i % 1000000;
      String miStr = (mi == 1) ? "un million" : "${convertir(mi)} millions";
      return r == 0 ? miStr : "$miStr ${convertir(r)}";
    }
    return i.toString(); // Sécurité pour les nombres géants
  }

  // Nettoyage des espaces doubles et tirets mal placés
  return convertir(n).replaceAll(RegExp(r'\s+'), ' ').trim();
}

  }
