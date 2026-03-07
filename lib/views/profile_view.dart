import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';
import 'package:taurus_pro_format/themes/app_colors.dart';
import '../models/company.dart';
import '../services/company_service.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  final CompanyService _companyService = CompanyService();
  final ImagePicker _picker = ImagePicker();

  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.transparent,
  );

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _subtitleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _managerController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _primaryColorController = TextEditingController();
  final TextEditingController _secondaryColorController = TextEditingController();

  String? _logoPath;
  String? _header1Path;
  String? _header2Path;
  String? _signaturePath;

  bool _isLoading = true;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _signatureController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final company = await _companyService.getCompanyProfile();
    if (company != null) {
      setState(() {
        _nameController.text = company.name;
        _subtitleController.text = company.subtitle;
        _descController.text = company.description;
        _managerController.text = company.managerName;
        _phoneController.text = company.phone;
        _addressController.text = company.address;
        _countryController.text = company.countryCode;
        _primaryColorController.text = company.primaryColor;
        _secondaryColorController.text = company.secondaryColor;
        _logoPath = company.logoPath;
        _header1Path = company.headerImage1;
        _header2Path = company.headerImage2;
        _signaturePath = company.signaturePath;
      });
    }
    setState(() => _isLoading = false);
  }

  // --- LOGIQUE DE SIGNATURE ---
  Future<void> _showSignatureDialog() async {
    _signatureController.clear();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Dessinez votre signature"),
        content: Container(
          width: double.maxFinite,
          height: 250,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Signature(controller: _signatureController, backgroundColor: Colors.white),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          TextButton(onPressed: () => _signatureController.clear(), child: const Text("Effacer")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
            onPressed: () async {
              if (_signatureController.isNotEmpty) {
                final Uint8List? data = await _signatureController.toPngBytes();
                if (data != null) {
                  final directory = await getApplicationDocumentsDirectory();
                  final String fileName = 'sig_${DateTime.now().millisecondsSinceEpoch}.png';
                  final String path = '${directory.path}/$fileName';
                  
                  if (_signaturePath != null && _signaturePath!.isNotEmpty) {
                    final oldFile = File(_signaturePath!);
                    if (await oldFile.exists()) await oldFile.delete();
                  }

                  await File(path).writeAsBytes(data);
                  setState(() => _signaturePath = path);
                  if (mounted) Navigator.pop(context);
                }
              }
            },
            child: const Text("Valider", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(String type) async {
    if (!_isEditing) return;
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      setState(() {
        if (type == 'logo') _logoPath = pickedFile.path;
        if (type == 'h1') _header1Path = pickedFile.path;
        if (type == 'h2') _header2Path = pickedFile.path;
        if (type == 'signature') _signaturePath = pickedFile.path;
      });
    }
  }

  void _confirmDeleteImage(String type, String label) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Supprimer $label ?"),
        content: const Text("Voulez-vous vraiment retirer cette image ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          TextButton(
            onPressed: () {
              setState(() {
                if (type == 'logo') _logoPath = null;
                if (type == 'h1') _header1Path = null;
                if (type == 'h2') _header2Path = null;
                if (type == 'signature') _signaturePath = null;
              });
              Navigator.pop(context);
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final newCompany = Company(
        name: _nameController.text,
        subtitle: _subtitleController.text,
        description: _descController.text,
        managerName: _managerController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        countryCode: _countryController.text,
        logoPath: _logoPath ?? "",
        signaturePath: _signaturePath ?? "",
        headerImage1: _header1Path ?? "",
        headerImage2: _header2Path ?? "",
        primaryColor: _primaryColorController.text,
        secondaryColor: _secondaryColorController.text,
      );

      final success = await _companyService.updateCompanyProfile(newCompany);
      if (success) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profil mis à jour avec succès !"), backgroundColor: AppColors.primaryGreen),
        );
      }
    }
  }

  Widget _buildSafeImage(String? path, {required BoxFit fit, IconData placeholder = Icons.image}) {
    if (path == null || path.isEmpty) return Icon(placeholder, color: Colors.grey[400], size: 30);
    final file = File(path);
    if (!file.existsSync()) return Icon(Icons.broken_image_outlined, color: Colors.grey[400], size: 30);
    return Image.file(file, fit: fit, key: ValueKey(path), errorBuilder: (c, e, s) => const Icon(Icons.warning, color: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: const Text("ÉDITION PROFIL", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit, color: _isEditing ? Colors.red : AppColors.primaryGreen),
            onPressed: () => setState(() => _isEditing = !_isEditing),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: _buildLogoPicker()),
              const SizedBox(height: 30),
              _buildSectionTitle("ENTREPRISE"),
              _buildTextField(_nameController, "Nom", Icons.business),
              _buildTextField(_subtitleController, "Slogan", Icons.subtitles),
              _buildTextField(_addressController, "Adresse", Icons.location_on),
              _buildTextField(_descController, "Activités", Icons.info, maxLines: 2),
              
              const SizedBox(height: 20),
              _buildSectionTitle("COULEURS PDF"),
              Row(
                children: [
                  Expanded(child: _buildColorField(_primaryColorController, "Titres")),
                  const SizedBox(width: 15),
                  Expanded(child: _buildColorField(_secondaryColorController, "Tableaux")),
                ],
              ),

              const SizedBox(height: 30),
              _buildSectionTitle("COORDONNÉES & SIGNATURE"),
              _buildTextField(_managerController, "Signataire", Icons.person),
              
              // LIGNE TÉLÉPHONE RÉINTÉGRÉE ICI
              Row(
                children: [
                  Expanded(flex: 1, child: _buildTextField(_countryController, "Code", Icons.flag)),
                  const SizedBox(width: 10),
                  Expanded(flex: 3, child: _buildTextField(_phoneController, "Téléphone", Icons.phone)),
                ],
              ),
              
              _buildSignaturePicker(),

              const SizedBox(height: 30),
              _buildSectionTitle("ENTÊTE PDF (IMAGES)"),
              Row(
                children: [
                  Expanded(child: _buildSquarePicker("H. Gauche", _header1Path, 'h1')),
                  const SizedBox(width: 15),
                  Expanded(child: _buildSquarePicker("H. Droite", _header2Path, 'h2')),
                ],
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      floatingActionButton: _isEditing ? FloatingActionButton.extended(
        onPressed: _saveProfile,
        label: const Text("ENREGISTRER", style: TextStyle(color: Colors.white)),
        icon: const Icon(Icons.save, color: Colors.white),
        backgroundColor: AppColors.primaryGreen,
      ) : null,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        enabled: _isEditing,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: _isEditing ? AppColors.primaryGreen : Colors.grey),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: !_isEditing,
          fillColor: Colors.grey[100],
        ),
        validator: (v) => v!.isEmpty ? "Requis" : null,
      ),
    );
  }

  Widget _buildColorField(TextEditingController controller, String label) {
    Color displayColor = Colors.grey;
    try { displayColor = Color(int.parse(controller.text.replaceFirst('#', '0xff'))); } catch (_) {}
    return GestureDetector(
      onTap: () {
        if (!_isEditing) return;
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            content: ColorPicker(pickerColor: displayColor, onColorChanged: (c) => setState(() => controller.text = '#${c.value.toRadixString(16).substring(2).toUpperCase()}')),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Ok"))],
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
        child: Row(children: [CircleAvatar(backgroundColor: displayColor, radius: 8), const SizedBox(width: 8), Text(label, style: const TextStyle(fontSize: 10))]),
      ),
    );
  }

  Widget _buildLogoPicker() {
    final bool hasImage = _logoPath != null && _logoPath!.isNotEmpty && File(_logoPath!).existsSync();
    return Stack(
      children: [
        GestureDetector(
          onTap: () => _pickImage('logo'),
          child: Container(
            width: 100, height: 100,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.primaryGreen, width: 2)),
            child: ClipOval(child: _buildSafeImage(_logoPath, fit: BoxFit.cover)),
          ),
        ),
        if (_isEditing && hasImage)
          Positioned(right: 0, child: CircleAvatar(radius: 14, backgroundColor: Colors.red, child: IconButton(icon: const Icon(Icons.close, size: 14, color: Colors.white), onPressed: () => _confirmDeleteImage('logo', 'Logo')))),
      ],
    );
  }

  Widget _buildSignaturePicker() {
    final bool hasImage = _signaturePath != null && _signaturePath!.isNotEmpty && File(_signaturePath!).existsSync();
    return Column(
      children: [
        Stack(
          children: [
            Container(
              height: 120, width: double.infinity,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
              child: _buildSafeImage(_signaturePath, fit: BoxFit.contain, placeholder: Icons.gesture),
            ),
            if (_isEditing && hasImage)
              Positioned(top: 5, right: 5, child: CircleAvatar(radius: 14, backgroundColor: Colors.red, child: IconButton(icon: const Icon(Icons.close, size: 14, color: Colors.white), onPressed: () => _confirmDeleteImage('signature', 'Signature')))),
          ],
        ),
        if (_isEditing) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: OutlinedButton(onPressed: () => _pickImage('signature'), child: const Text("Galerie"))),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton(onPressed: _showSignatureDialog, style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white), child: const Text("Signer"))),
            ],
          )
        ],
      ],
    );
  }

  Widget _buildSquarePicker(String label, String? path, String type) {
    final bool hasImage = path != null && path.isNotEmpty && File(path).existsSync();
    return Column(
      children: [
        Stack(
          children: [
            GestureDetector(
              onTap: () => _pickImage(type),
              child: AspectRatio(aspectRatio: 1, child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)), child: ClipRRect(borderRadius: BorderRadius.circular(10), child: _buildSafeImage(path, fit: BoxFit.cover)))),
            ),
            if (_isEditing && hasImage)
              Positioned(top: 5, right: 5, child: CircleAvatar(radius: 12, backgroundColor: Colors.red, child: IconButton(icon: const Icon(Icons.close, size: 12, color: Colors.white), onPressed: () => _confirmDeleteImage(type, label)))),
          ],
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}