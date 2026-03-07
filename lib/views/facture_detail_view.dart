import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../themes/app_colors.dart';
import '../services/pdf_service.dart';
import '../services/client_service.dart';
import '../services/article_service.dart';
import '../services/facture_service.dart';
import '../services/achat_service.dart';
import '../models/facture.dart';
import '../models/article.dart';
import '../models/client.dart';
import '../models/achat.dart';

class LigneFacture {
  final TextEditingController qteController = TextEditingController(text: "1");
  final TextEditingController designationController = TextEditingController();
  final TextEditingController prixUController = TextEditingController(text: "0");
  String? articleId;
  double totalLigne = 0;

  void dispose() {
    qteController.dispose();
    designationController.dispose();
    prixUController.dispose();
  }
}

class FactureDetailView extends StatefulWidget {
  final Facture facture;
  const FactureDetailView({super.key, required this.facture});

  @override
  State<FactureDetailView> createState() => _FactureDetailViewState();
}

class _FactureDetailViewState extends State<FactureDetailView> {
  final ClientService _clientService = ClientService();
  final ArticleService _articleService = ArticleService();
  final FactureService _factureService = FactureService();
  final AchatService _achatService = AchatService();

  List<LigneFacture> lignes = [];
  List<Client> _clientsBD = [];
  List<Article> _articlesBD = [];

  late TextEditingController mainDoeuvreController;
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController travailController;

  double totalAchats = 0;
  double totalGeneral = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    mainDoeuvreController = TextEditingController(text: widget.facture.mainDoeuvre.toInt().toString());
    nameController = TextEditingController();
    phoneController = TextEditingController();
    travailController = TextEditingController(text: widget.facture.title);
    
    _initData();
    mainDoeuvreController.addListener(_calculerTotaux);
  }

  @override
  void dispose() {
    mainDoeuvreController.dispose();
    nameController.dispose();
    phoneController.dispose();
    travailController.dispose();
    for (var l in lignes) l.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    _clientsBD = await _clientService.fetchAll();
    _articlesBD = await _articleService.fetchAll();
    final achatsExistants = await _achatService.getAchatsByFacture(widget.facture.id);

    if (mounted) {
      setState(() {
        try {
          final client = _clientsBD.firstWhere((c) => c.id == widget.facture.clientId);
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
              orElse: () => Article(id: '', designation: 'Article inconnu', prixUnitaire: achat.prixUnitaire),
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

  Future<void> _sauvegarderDonnees() async {
    _calculerTotaux();
    String nomSaisi = nameController.text.trim().isEmpty ? "Client Passage" : nameController.text.trim();
    Client clientFinal;
    try {
      clientFinal = _clientsBD.firstWhere((c) => c.name.toLowerCase() == nomSaisi.toLowerCase());
    } catch (e) {
      clientFinal = Client(
        id: "CLT-${DateTime.now().millisecondsSinceEpoch}",
        name: nomSaisi,
        phoneNumber: phoneController.text.trim(),
      );
    }
    await _clientService.save(clientFinal);

    List<Achat> nouveauxAchats = [];
    for (var ligne in lignes) {
      String desig = ligne.designationController.text.trim();
      if (desig.isEmpty) continue;
      double prixU = double.tryParse(ligne.prixUController.text) ?? 0;
      int qte = int.tryParse(ligne.qteController.text) ?? 0;

      Article? art;
      try {
        art = _articlesBD.firstWhere((a) => a.designation.toLowerCase() == desig.toLowerCase());
      } catch (e) {
        art = Article(
          id: "ART-${DateTime.now().microsecondsSinceEpoch}-${lignes.indexOf(ligne)}",
          designation: desig,
          prixUnitaire: prixU,
        );
        await _articleService.save(art);
      }

      nouveauxAchats.add(Achat(
        id: "ACH-${widget.facture.id}-${lignes.indexOf(ligne)}",
        factureId: widget.facture.id,
        articleId: art.id,
        quantite: qte,
        prixUnitaire: prixU,
      ));
    }

    widget.facture.totalAchat = totalAchats;
    widget.facture.mainDoeuvre = double.tryParse(mainDoeuvreController.text) ?? 0;
    widget.facture.clientId = clientFinal.id;
    widget.facture.title = travailController.text.trim();

    await _factureService.save(widget.facture);
    await _achatService.sauvegarderPlusieurs(nouveauxAchats);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.primaryGreen)));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.facture.isProforma ? "PRO FORMA" : "FACTURE RÉELLE", 
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: widget.facture.isProforma ? Colors.orange : AppColors.primaryGreen,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: () async {
            await _sauvegarderDonnees();
            if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Enregistré")));
          }),
          IconButton(icon: const Icon(Icons.print), onPressed: () async {
            await _sauvegarderDonnees();
            final client = Client(id: 'tmp', name: nameController.text, phoneNumber: phoneController.text);
            PdfService.genererEtAfficherPdf(widget.facture, client, lignes);
          }),
          IconButton(icon: const Icon(Icons.share), onPressed: () async {
            await _sauvegarderDonnees();
            final client = Client(id: 'tmp', name: nameController.text, phoneNumber: phoneController.text);
            PdfService.genererEtEnvoyerPdf(widget.facture, client, lignes);
          }),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            _buildStatusAndTypeSelectors(),
            const SizedBox(height: 15),
            _buildProjectTitleSection(),
            const SizedBox(height: 15),
            _buildHeaderSection(),
            const SizedBox(height: 20),
            _buildTableHead(),
            ...lignes.asMap().entries.map((entry) => _buildEditableRow(entry.value, entry.key)),
            TextButton.icon(
              onPressed: _ajouterLigne,
              icon: const Icon(Icons.add_circle, color: AppColors.primaryGreen),
              label: const Text("Ajouter un article", style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 20),
            _buildSummarySection(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusAndTypeSelectors() {
    // Logique : Si Proforma, on n'affiche que Brouillon et Envoyée
    List<String> options = widget.facture.isProforma 
        ? ['Brouillon', 'Envoyée'] 
        : ['Brouillon', 'Envoyée', 'Payée'];

    // Sécurité : si on bascule en Proforma alors que c'était 'Payée'
    if (widget.facture.isProforma && widget.facture.status == 'Payée') {
      widget.facture.status = 'Envoyée';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("OFFICIELLE", style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold, fontSize: 12)),
              Switch(
                value: widget.facture.isProforma,
                inactiveThumbColor: AppColors.primaryGreen,
                activeColor: Colors.orange,
                onChanged: (val) => setState(() => widget.facture.isProforma = val),
              ),
              const Text("PRO FORMA", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Statut :", style: TextStyle(fontWeight: FontWeight.bold)),
              DropdownButton<String>(
                value: widget.facture.status,
                underline: const SizedBox(),
                items: options.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) => setState(() => widget.facture.status = val!),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProjectTitleSection() {
    return TextField(
      controller: travailController,
      maxLines: 2,
      decoration: const InputDecoration(labelText: "OBJET DU TRAVAIL", filled: true, fillColor: Colors.white, border: OutlineInputBorder()),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("N° : ${widget.facture.number}", style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(DateFormat('dd/MM/yyyy').format(widget.facture.date), style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 15),
          Autocomplete<Client>(
            optionsBuilder: (textValue) => _clientsBD.where((c) => c.name.toLowerCase().contains(textValue.text.toLowerCase())),
            displayStringForOption: (c) => c.name,
            onSelected: (c) => setState(() { nameController.text = c.name; phoneController.text = c.phoneNumber; }),
            fieldViewBuilder: (ctx, ctrl, node, onSub) {
              if (ctrl.text.isEmpty && nameController.text.isNotEmpty) ctrl.text = nameController.text;
              return TextField(
                controller: ctrl,
                focusNode: node,
                onChanged: (v) => nameController.text = v,
                decoration: const InputDecoration(labelText: "Client", prefixIcon: Icon(Icons.person), border: OutlineInputBorder()),
              );
            },
          ),
          const SizedBox(height: 10),
          TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Téléphone", prefixIcon: Icon(Icons.phone), border: OutlineInputBorder())),
        ],
      ),
    );
  }

  Widget _buildTableHead() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: const BoxDecoration(color: AppColors.primaryGreen, borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
      child: const Row(
        children: [
          Expanded(flex: 1, child: Text("Qté", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          Expanded(flex: 3, child: Text("Désignation", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          Expanded(flex: 2, child: Text("Prix U", textAlign: TextAlign.right, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildEditableRow(LigneFacture ligne, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: index.isEven ? Colors.white : Colors.grey.shade50, border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
      child: Row(
        children: [
          Expanded(flex: 1, child: TextField(controller: ligne.qteController, keyboardType: TextInputType.number, textAlign: TextAlign.center, decoration: const InputDecoration(border: InputBorder.none))),
          // AUTOCOMPLÉTION ARTICLE
          Expanded(
            flex: 3, 
            child: Autocomplete<Article>(
              optionsBuilder: (textValue) => _articlesBD.where((a) => a.designation.toLowerCase().contains(textValue.text.toLowerCase())),
              displayStringForOption: (a) => a.designation,
              onSelected: (a) => setState(() {
                ligne.designationController.text = a.designation;
                ligne.prixUController.text = a.prixUnitaire.toInt().toString();
                _calculerTotaux();
              }),
              fieldViewBuilder: (ctx, ctrl, node, onSub) {
                if (ctrl.text.isEmpty && ligne.designationController.text.isNotEmpty) ctrl.text = ligne.designationController.text;
                return TextField(
                  controller: ctrl,
                  focusNode: node,
                  onChanged: (v) => ligne.designationController.text = v,
                  decoration: const InputDecoration(border: InputBorder.none, hintText: "Article..."),
                );
              },
            ),
          ),
          Expanded(flex: 2, child: TextField(controller: ligne.prixUController, keyboardType: TextInputType.number, textAlign: TextAlign.right, decoration: const InputDecoration(border: InputBorder.none))),
          IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 20), onPressed: () => setState(() { lignes.removeAt(index); _calculerTotaux(); })),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: 250,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
        child: Column(
          children: [
            _rowSummary("Total Articles:", "${totalAchats.toInt()} F"),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Main d'œuvre:"),
                SizedBox(width: 80, child: TextField(controller: mainDoeuvreController, textAlign: TextAlign.right, keyboardType: TextInputType.number, style: const TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
            const Divider(thickness: 2),
            _rowSummary("TOTAL GÉNÉRAL:", "${totalGeneral.toInt()} F", isBold: true, color: AppColors.primaryGreen),
          ],
        ),
      ),
    );
  }

  Widget _rowSummary(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: isBold ? 16 : 14)),
        ],
      ),
    );
  }
}