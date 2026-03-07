import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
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

  /// Affiche l'aperçu avant impression
  static Future<void> genererEtAfficherPdf(
      Facture facture, Client client, List<dynamic> lignes) async {
    final Uint8List bytes = await _genererDocumentPdf(facture, client, lignes);
    await Printing.layoutPdf(
        onLayout: (format) => bytes, name: 'Facture_${facture.number}.pdf');
  }

  /// Partage le PDF via le menu natif (WhatsApp, Email, etc.)
  static Future<void> genererEtEnvoyerPdf(
      Facture facture, Client client, List<dynamic> lignes) async {
    final Uint8List pdfBytes = await _genererDocumentPdf(facture, client, lignes);

    final directory = await getTemporaryDirectory();
    final filePath = '${directory.path}/Facture_${facture.number}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(filePath);
    await file.writeAsBytes(pdfBytes);

    final company = await _companyService.getCompanyProfile();
    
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

  /// Cœur de la génération du document
  static Future<Uint8List> _genererDocumentPdf(
      Facture facture, Client client, List<dynamic> lignes) async {
    final pdf = pw.Document();
    final Company? company = await _companyService.getCompanyProfile();
    final String userKey = await SecurityService.getOrCreateUserKey();

    // Couleurs
    final PdfColor pColor = AppColors.parseHexColor(company?.primaryColor ?? "#000000");
    final PdfColor sColor = AppColors.parseHexColor(company?.secondaryColor ?? "#6F767D");

    // Sécurité QR Code
    final String rawData = "${facture.number}|${facture.montantTotalFinal.toInt()}";
    final String sig = _genererSignature(rawData, userKey);
    final String qrData = "$rawData|$userKey|$sig";

    // Chargement asynchrone des images
    pw.MemoryImage? imgG, imgD, logoFiligrane, signImg;
    if (company != null) {
      if (company.headerImage1.isNotEmpty && await File(company.headerImage1).exists()) {
        imgG = pw.MemoryImage(await File(company.headerImage1).readAsBytes());
      }
      if (company.headerImage2.isNotEmpty && await File(company.headerImage2).exists()) {
        imgD = pw.MemoryImage(await File(company.headerImage2).readAsBytes());
      }
      if (company.logoPath.isNotEmpty && await File(company.logoPath).exists()) {
        logoFiligrane = pw.MemoryImage(await File(company.logoPath).readAsBytes());
      }
      if (company.signaturePath.isNotEmpty && await File(company.signaturePath).exists()) {
        signImg = pw.MemoryImage(await File(company.signaturePath).readAsBytes());
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(35),
        header: (context) => _buildHeader(imgG, imgD, company, pColor),
        // Pied de page sans numéro de page
        footer: (context) => pw.SizedBox(height: 20), 
        build: (context) => [
          pw.Stack(
            children: [
              if (logoFiligrane != null)
                pw.Center(
                  child: pw.Opacity(
                      opacity: 0.15,
                      child: pw.Image(logoFiligrane, width: 350)),
                ),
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
                  pw.SizedBox(height: 50),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      _buildQrZone(qrData),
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

  static pw.Widget _buildHeader(pw.MemoryImage? g, pw.MemoryImage? d, Company? c, PdfColor color) {
    return pw.Column(children: [
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.SizedBox(width: 70, height: 70, child: g != null ? pw.Image(g) : pw.SizedBox()),
        pw.Expanded(
            child: pw.Column(children: [
          pw.Text(c?.name ?? "ENTREPRISE",
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: color)),
          pw.Text(c?.subtitle ?? "", style: pw.TextStyle(fontSize: 14, fontStyle: pw.FontStyle.italic)),
          pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 2),
              child: pw.Text(c?.description ?? "", textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 10))),
          pw.Text(c?.address ?? "", style: const pw.TextStyle(fontSize: 9)),
          pw.Text("Tél: ${c?.phone ?? ''}", style: const pw.TextStyle(fontSize: 9)),
        ])),
        pw.SizedBox(width: 70, height: 70, child: d != null ? pw.Image(d) : pw.SizedBox()),
      ]),
      pw.SizedBox(height: 10),
      pw.Divider(thickness: 1.5, color: color),
    ]);
  }

  static pw.Widget _buildInfosEntete(Facture f, Client cl) {
    String typeDoc = f.isProforma ? "PRO FORMA" : "DÉFINITIVE";
    String labelNumber = f.number.replaceAll("PRO-", "").replaceAll("FAC-", "");

    return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text("Date : ${f.date.day}/${f.date.month}/${f.date.year}", style: const pw.TextStyle(fontSize: 10))),
      pw.SizedBox(height: 5),
      pw.Center(
          child: pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: const pw.BoxDecoration(color: PdfColors.grey100),
            child: pw.Text("FACTURE $typeDoc N° $labelNumber",
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13)),
          )),
      pw.SizedBox(height: 15),
      pw.Text("CLIENT : ${cl.name.toUpperCase()}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
      pw.Text("OBJET : ${f.title}", style: const pw.TextStyle(fontSize: 10)),
    ]);
  }

  static pw.Widget _buildTableau(List<dynamic> lignes, PdfColor sColor) {
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 9),
      headerDecoration: pw.BoxDecoration(color: sColor),
      cellStyle: const pw.TextStyle(fontSize: 9),
      columnWidths: {
        0: const pw.FixedColumnWidth(40),
        1: const pw.FlexColumnWidth(),
        2: const pw.FixedColumnWidth(80),
        3: const pw.FixedColumnWidth(80),
      },
      headers: ['QTÉ', 'DÉSIGNATION', 'PRIX U.', 'TOTAL'],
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
            width: 180,
            child: pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                children: [
                  _rowRecap("TOTAL ARTICLES", "${f.totalAchat.toInt()} F"),
                  _rowRecap("MAIN D'OEUVRE", "${f.mainDoeuvre.toInt()} F"),
                  _rowRecap("NET À PAYER", "${f.montantTotalFinal.toInt()} F", isBold: true),
                ])));
  }

  static pw.TableRow _rowRecap(String label, String value, {bool isBold = false}) {
    final style = pw.TextStyle(fontSize: 10, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal);
    return pw.TableRow(children: [
      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(label, style: style)),
      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(value, style: style, textAlign: pw.TextAlign.right)),
    ]);
  }

  static pw.Widget _buildTotalLettres(Facture f) {
    final int montant = f.montantTotalFinal.toInt();
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey200, style: pw.BorderStyle.dashed)),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text("Arrêtée la présente ${f.isProforma ? "pro forma" : "facture"} à la somme de :",
            style: pw.TextStyle(fontStyle: pw.FontStyle.italic, fontSize: 9)),
        pw.SizedBox(height: 3),
        pw.Text("${_nombreEnLettres(montant).toUpperCase()} FRANCS CFA",
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
      ]),
    );
  }

  static pw.Widget _buildQrZone(String data) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.BarcodeWidget(
          barcode: pw.Barcode.qrCode(),
          data: data,
          width: 65,
          height: 65,
        ),
        pw.SizedBox(height: 4),
        pw.Text("Authenticité garantie", style: const pw.TextStyle(fontSize: 6, color: PdfColors.grey700)),
      ],
    );
  }

  static pw.Widget _buildSignatureZone(Company? c, pw.MemoryImage? signImg) {
    return pw.Column(children: [
      pw.Text("Le Responsable", style: pw.TextStyle(decoration: pw.TextDecoration.underline, fontSize: 10, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 5),
      if (signImg != null) pw.Image(signImg, width: 110, height: 50) else pw.SizedBox(height: 50),
      pw.Text(c?.managerName ?? "", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
    ]);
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
      if (i < 80) return "soixante-${convertir(10 + i % 10)}";
      if (i < 90) {
        int u = i % 10;
        return u == 0 ? "quatre-vingts" : "quatre-vingt-${units[u]}";
      }
      if (i < 100) return "quatre-vingt-${convertir(10 + i % 10)}";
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
      return i.toString();
    }
    return convertir(n).replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}