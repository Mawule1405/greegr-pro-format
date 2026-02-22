import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:taurus_pro_format/themes/app_colors.dart'; // Importation cruciale
import 'package:taurus_pro_format/services/pdf_service.dart';
import 'package:taurus_pro_format/services/client_service.dart';
import 'package:taurus_pro_format/services/article_service.dart';
import 'package:taurus_pro_format/services/facture_service.dart';
import 'package:taurus_pro_format/services/achat_service.dart';
import '../models/facture.dart';
import '../models/article.dart';
import '../models/client.dart';
import '../models/achat.dart';

class LigneFacture {
  TextEditingController qteController = TextEditingController(text: "1");
  TextEditingController designationController = TextEditingController();
  TextEditingController prixUController = TextEditingController(text: "0");
  String? articleId;
  double totalLigne = 0;
}

class FactureDetailView extends StatefulWidget {
  final Facture facture;
  const FactureDetailView({super.key, required this.facture});

  @override
  State<FactureDetailView> createState() => _FactureDetailViewState();
}

class _FactureDetailViewState extends State<FactureDetailView> {
  // Les constantes locales ont été supprimées au profit de AppColors

  final ClientService _clientService = ClientService();
  final ArticleService _articleService = ArticleService();
  final FactureService _factureService = FactureService();
  final AchatService _achatService = AchatService();

  List<LigneFacture> lignes = [];
  List<Client> _clientsBD = [];
  List<Article> _articlesBD = [];

  TextEditingController mainDoeuvreController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  late TextEditingController travailController;

  double totalAchats = 0;
  double totalGeneral = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    travailController = TextEditingController(text: widget.facture.title);
    _initData();
    mainDoeuvreController.addListener(_calculerTotaux);
  }

  Future<void> _initData() async {
    _clientsBD = await _clientService.fetchAll();
    _articlesBD = await _articleService.fetchAll();
    final achatsExistants =
        await _achatService.getAchatsByFacture(widget.facture.id);

    setState(() {
      mainDoeuvreController.text =
          widget.facture.mainDoeuvre.toInt().toString();

      try {
        final client =
            _clientsBD.firstWhere((c) => c.id == widget.facture.clientId);
        nameController.text = client.name;
        phoneController.text = client.phoneNumber;
      } catch (_) {}

      if (achatsExistants.isEmpty) {
        _ajouterLigne();
      } else {
        for (var achat in achatsExistants) {
          final ligne = LigneFacture();
          ligne.qteController.text = achat.quantite.toString();
          ligne.prixUController.text = achat.prixUnitaire.toInt().toString();
          ligne.articleId = achat.articleId;

          final art = _articlesBD.firstWhere(
            (a) => a.id == achat.articleId,
            orElse: () => Article(
                id: '',
                designation: 'Article inconnu',
                prixUnitaire: achat.prixUnitaire),
          );
          ligne.designationController.text = art.designation;

          ligne.qteController.addListener(_calculerTotaux);
          ligne.prixUController.addListener(_calculerTotaux);
          lignes.add(ligne);
        }
      }
      _isLoading = false;
    });
    _calculerTotaux();
  }

  void _calculerTotaux() {
    double nouveauTotalAchats = 0;
    for (var ligne in lignes) {
      double qte = double.tryParse(ligne.qteController.text) ?? 0;
      double prix = double.tryParse(ligne.prixUController.text) ?? 0;
      ligne.totalLigne = qte * prix;
      nouveauTotalAchats += ligne.totalLigne;
    }
    double mo = double.tryParse(mainDoeuvreController.text) ?? 0;
    setState(() {
      totalAchats = nouveauTotalAchats;
      totalGeneral = totalAchats + mo;
    });
  }

  void _ajouterLigne() {
    setState(() {
      LigneFacture nouvelleLigne = LigneFacture();
      nouvelleLigne.qteController.addListener(_calculerTotaux);
      nouvelleLigne.prixUController.addListener(_calculerTotaux);
      lignes.add(nouvelleLigne);
    });
  }

  Future<void> _choisirDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: widget.facture.date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryGreen,
              onPrimary: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => widget.facture.date = picked);
    }
  }

  Future<void> _sauvegarderDonnees() async {
    _calculerTotaux();

    String nomSaisi = nameController.text.trim().isEmpty
        ? "Client Passage"
        : nameController.text.trim();
    Client? clientFinal;

    try {
      clientFinal = _clientsBD
          .firstWhere((c) => c.name.toLowerCase() == nomSaisi.toLowerCase());
      clientFinal = Client(
          id: clientFinal.id,
          name: nomSaisi,
          phoneNumber: phoneController.text.trim());
    } catch (e) {
      clientFinal = Client(
        id: "CLT-${DateTime.now().millisecondsSinceEpoch}",
        name: nomSaisi,
        phoneNumber: phoneController.text.trim(),
      );
    }

    try {
      await _clientService.save(clientFinal);
    } catch (_) {}

    List<Achat> nouveauxAchats = [];
    for (var ligne in lignes) {
      String desig = ligne.designationController.text.trim();
      if (desig.isEmpty) continue;

      double prixU = double.tryParse(ligne.prixUController.text) ?? 0;
      int qte = int.tryParse(ligne.qteController.text) ?? 0;

      Article? art;
      try {
        art = _articlesBD.firstWhere(
            (a) => a.designation.toLowerCase() == desig.toLowerCase());
      } catch (e) {
        art = Article(
          id: "ART-${DateTime.now().microsecondsSinceEpoch}-${lignes.indexOf(ligne)}",
          designation: desig,
          prixUnitaire: prixU,
        );
        await _articleService.save(art);
        _articlesBD.add(art);
      }

      nouveauxAchats.add(Achat(
        id: "ACH-${DateTime.now().microsecondsSinceEpoch}-${lignes.indexOf(ligne)}",
        factureId: widget.facture.id,
        articleId: art.id,
        quantite: qte,
        prixUnitaire: prixU,
      ));
    }

    widget.facture.totalAchat = totalAchats;
    widget.facture.mainDoeuvre =
        double.tryParse(mainDoeuvreController.text) ?? 0;
    widget.facture.clientId = clientFinal.id;
    widget.facture.title = travailController.text.trim();

    await _factureService.save(widget.facture);
    await _achatService.sauvegarderPlusieurs(nouveauxAchats);

    _clientsBD = await _clientService.fetchAll();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Enregistrement réussi"),
          backgroundColor: AppColors.primaryGreen));
    }
  }

  void _onPdfPressed() async {
    await _sauvegarderDonnees();
    final clientActuel = Client(
      id: 'temp',
      name: nameController.text.isEmpty ? "Client" : nameController.text,
      phoneNumber: phoneController.text,
    );
    PdfService.genererEtAfficherPdf(widget.facture, clientActuel, lignes);
  }

  void _onPdfSended() async {
    await _sauvegarderDonnees();
    final clientActuel = Client(
      id: 'temp',
      name: nameController.text.isEmpty ? "Client" : nameController.text,
      phoneNumber: phoneController.text,
    );
    PdfService.genererEtEnvoyerPdf(widget.facture, clientActuel, lignes);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(
          body: Center(
              child: CircularProgressIndicator(color: AppColors.primaryGreen)));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("MODIFIER LA FACTURE",
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryGreen,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
              icon: const Icon(Icons.save), onPressed: _sauvegarderDonnees),
          IconButton(
              icon: const Icon(Icons.picture_as_pdf), onPressed: _onPdfPressed),
          IconButton(icon: const Icon(Icons.share), onPressed: _onPdfSended),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            _buildProjectTitleSection(),
            const SizedBox(height: 15),
            _buildHeaderSection(),
            const SizedBox(height: 20),
            _buildTableHead(),
            ...lignes
                .asMap()
                .entries
                .map((entry) => _buildEditableRow(entry.value, entry.key)),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: _ajouterLigne,
              icon: const Icon(Icons.add_circle, color: AppColors.primaryGreen),
              label: const Text("Ajouter une ligne d'achat",
                  style: TextStyle(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 20),
            _buildSummarySection(),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectTitleSection() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: AppColors.primaryGreen.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primaryGreen.withOpacity(0.2))),
      child: TextField(
        controller: travailController,
        maxLines: 2,
        style: const TextStyle(fontWeight: FontWeight.w500),
        decoration: const InputDecoration(
          labelText: "TRAVAIL À RÉALISER (OBJET)",
          labelStyle:
              TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold),
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)
          ]),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("N° : ${widget.facture.number}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: AppColors.textDark)),
              InkWell(
                onTap: _choisirDate,
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 14, color: AppColors.primaryGreen),
                    const SizedBox(width: 5),
                    Text(DateFormat('dd/MM/yyyy').format(widget.facture.date),
                        style: const TextStyle(
                            color: AppColors.textDark,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Autocomplete<Client>(
            displayStringForOption: (Client c) => c.name,
            optionsBuilder: (textValue) => _clientsBD.where((c) =>
                c.name.toLowerCase().contains(textValue.text.toLowerCase())),
            onSelected: (Client c) => setState(() {
              nameController.text = c.name;
              phoneController.text = c.phoneNumber;
            }),
            fieldViewBuilder: (ctx, ctrl, node, onSub) {
              if (nameController.text.isNotEmpty && ctrl.text.isEmpty)
                ctrl.text = nameController.text;
              return TextField(
                controller: ctrl,
                focusNode: node,
                onChanged: (val) => nameController.text = val,
                decoration: const InputDecoration(
                    labelText: "Nom du Client",
                    prefixIcon:
                        Icon(Icons.person, color: AppColors.primaryGreen),
                    border: OutlineInputBorder()),
              );
            },
          ),
          const SizedBox(height: 15),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
                labelText: "Téléphone Client",
                prefixIcon: Icon(Icons.phone, color: AppColors.primaryGreen),
                border: OutlineInputBorder()),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHead() {
    return Container(
      decoration: const BoxDecoration(
          color: AppColors.primaryGreen,
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8), topRight: Radius.circular(8))),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      child: const Row(
        children: [
          Expanded(
              flex: 1,
              child: Text("Qté",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold))),
          Expanded(
              flex: 3,
              child: Text("Désignation",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold))),
          Expanded(
              flex: 2,
              child: Text("Prix U",
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold))),
          SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildEditableRow(LigneFacture ligne, int index) {
    return Container(
      color: index % 2 == 0 ? Colors.white : AppColors.background,
      child: Row(
        children: [
          Expanded(
              flex: 1,
              child: TextField(
                  controller: ligne.qteController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(border: InputBorder.none))),
          Expanded(
            flex: 3,
            child: Autocomplete<Article>(
              displayStringForOption: (Article a) => a.designation,
              optionsBuilder: (textValue) => _articlesBD.where((a) => a
                  .designation
                  .toLowerCase()
                  .contains(textValue.text.toLowerCase())),
              onSelected: (Article a) => setState(() {
                ligne.designationController.text = a.designation;
                ligne.prixUController.text = a.prixUnitaire.toInt().toString();
                _calculerTotaux();
              }),
              fieldViewBuilder: (ctx, ctrl, node, onSub) {
                if (ligne.designationController.text.isNotEmpty &&
                    ctrl.text.isEmpty)
                  ctrl.text = ligne.designationController.text;
                return TextField(
                  controller: ctrl,
                  focusNode: node,
                  onChanged: (val) => ligne.designationController.text = val,
                  decoration: const InputDecoration(
                      border: InputBorder.none, hintText: "Article..."),
                );
              },
            ),
          ),
          Expanded(
              flex: 2,
              child: TextField(
                  controller: ligne.prixUController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(border: InputBorder.none))),
          IconButton(
              icon: const Icon(Icons.remove_circle_outline,
                  color: Colors.red, size: 20),
              onPressed: () => setState(() {
                    lignes.removeAt(index);
                    _calculerTotaux();
                  })),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
            ]),
        child: Column(
          children: [
            _rowSummary("Total Achats:", "${totalAchats.toInt()} F"),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Main d'œuvre:",
                    style: TextStyle(fontWeight: FontWeight.w500)),
                SizedBox(
                    width: 100,
                    child: TextField(
                        controller: mainDoeuvreController,
                        textAlign: TextAlign.right,
                        keyboardType: TextInputType.number,
                        onChanged: (v) => _calculerTotaux(),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreen))),
              ],
            ),
            const Divider(height: 30),
            _rowSummary("TOTAL GÉNÉRAL:", "${totalGeneral.toInt()} F",
                isBold: true, color: AppColors.primaryGreen),
          ],
        ),
      ),
    );
  }

  Widget _rowSummary(String label, String value,
      {bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontSize: isBold ? 15 : 14)),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color ?? AppColors.textDark,
                fontSize: isBold ? 18 : 14)),
      ],
    );
  }
}
