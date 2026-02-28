import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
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

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _subtitleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _managerController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _primaryColorController = TextEditingController();
  final TextEditingController _secondaryColorController =
      TextEditingController();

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

  void _goBackToInvoices() {
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }

  // --- LOGIQUE DE SUPPRESSION ---
  void _confirmDeleteImage(String type, String label) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Supprimer $label ?"),
        content:
            const Text("Voulez-vous vraiment retirer cette image du profil ?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Annuler")),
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

  Future<void> _pickImage(String type) async {
    if (!_isEditing) return;
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      setState(() {
        if (type == 'logo') _logoPath = pickedFile.path;
        if (type == 'h1') _header1Path = pickedFile.path;
        if (type == 'h2') _header2Path = pickedFile.path;
        if (type == 'signature') _signaturePath = pickedFile.path;
      });
    }
  }

  void _pickColor(TextEditingController controller) {
    if (!_isEditing) return;
    Color initialColor = AppColors.primaryGreen;
    try {
      initialColor =
          Color(int.parse(controller.text.replaceFirst('#', '0xff')));
    } catch (_) {}

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Choisir une couleur"),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: initialColor,
            onColorChanged: (color) {
              setState(() {
                controller.text =
                    '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
              });
            },
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text("OK")),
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
          const SnackBar(
              content: Text("Profil mis à jour !"),
              backgroundColor: AppColors.primaryGreen),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        _goBackToInvoices();
      },
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      _isEditing ? "ÉDITION DU PROFIL" : "INFOS ENTREPRISE",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                          fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(child: _buildLogoPicker()),
                  const SizedBox(height: 30),
                  _buildSectionTitle("IDENTITÉ DE L'ENTREPRISE"),
                  _buildTextField(_nameController, "Nom", Icons.business),
                  _buildTextField(
                      _subtitleController, "Slogan", Icons.subtitles),
                  _buildTextField(
                      _addressController, "Adresse", Icons.location_city),
                  _buildTextField(_descController, "Description de l'activité",
                      Icons.info_outline,
                      maxLines: 3),
                  const SizedBox(height: 15),
                  _buildSectionTitle("COULEURS DU PDF"),
                  Row(
                    children: [
                      Expanded(
                          child: _buildColorField(
                              _primaryColorController, "Nom Entreprise")),
                      const SizedBox(width: 15),
                      Expanded(
                          child: _buildColorField(
                              _secondaryColorController, "Entête Table")),
                    ],
                  ),
                  const SizedBox(height: 25),
                  _buildSectionTitle("CONTACT"),
                  _buildTextField(
                      _managerController, "Responsable", Icons.person),
                  Row(
                    children: [
                      Expanded(
                          flex: 1,
                          child: _buildTextField(
                              _countryController, "Code", Icons.flag)),
                      const SizedBox(width: 10),
                      Expanded(
                          flex: 3,
                          child: _buildTextField(
                              _phoneController, "Téléphone", Icons.phone)),
                    ],
                  ),
                  const SizedBox(height: 25),
                  _buildSectionTitle("SIGNATURE OFFICIELLE"),
                  _buildSignaturePicker(),
                  const SizedBox(height: 25),
                  _buildSectionTitle("IMAGES D'ENTÊTE (CARRÉES)"),
                  Row(
                    children: [
                      Expanded(
                          child: _buildSquarePicker(
                              "H. Gauche", _header1Path, 'h1')),
                      const SizedBox(width: 15),
                      Expanded(
                          child: _buildSquarePicker(
                              "H. Droite", _header2Path, 'h2')),
                    ],
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              onPressed: () => _isEditing
                  ? _saveProfile()
                  : setState(() => _isEditing = true),
              backgroundColor:
                  _isEditing ? Colors.blue : AppColors.primaryGreen,
              child: Icon(_isEditing ? Icons.save : Icons.edit,
                  color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGETS AUXILIAIRES ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryGreen)),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        enabled: _isEditing,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon,
              color: _isEditing ? AppColors.primaryGreen : Colors.grey),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
                color:
                    _isEditing ? AppColors.primaryGreen : Colors.grey.shade400),
          ),
          filled: !_isEditing,
          fillColor: _isEditing ? Colors.transparent : Colors.grey[100],
        ),
        validator: (value) => value!.isEmpty ? "Requis" : null,
      ),
    );
  }

  Widget _buildColorField(TextEditingController controller, String label) {
    Color displayColor = Colors.grey;
    if (controller.text.isNotEmpty) {
      try {
        displayColor =
            Color(int.parse(controller.text.replaceFirst('#', '0xff')));
      } catch (_) {}
    }

    return GestureDetector(
      onTap: () => _pickColor(controller),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color:
                  _isEditing ? AppColors.primaryGreen : Colors.grey.shade400),
          color: _isEditing ? Colors.white : Colors.grey[100],
        ),
        child: Row(
          children: [
            Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                    color: displayColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black26))),
            const SizedBox(width: 10),
            Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 11, overflow: TextOverflow.ellipsis))),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoPicker() {
    final bool hasImage = _logoPath != null && _logoPath!.isNotEmpty;
    return Stack(
      children: [
        GestureDetector(
          onTap: () => _pickImage('logo'),
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: AppColors.primaryGreen, width: 2),
              image: hasImage
                  ? DecorationImage(
                      image: FileImage(File(_logoPath!)), fit: BoxFit.cover)
                  : null,
            ),
            child: !hasImage
                ? const Icon(Icons.business, size: 60, color: Colors.grey)
                : null,
          ),
        ),
        if (_isEditing && hasImage)
          Positioned(
            top: 0,
            right: 0,
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.red,
              child: IconButton(
                icon: const Icon(Icons.delete, size: 18, color: Colors.white),
                onPressed: () => _confirmDeleteImage('logo', 'le Logo'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSignaturePicker() {
    final bool hasImage = _signaturePath != null && _signaturePath!.isNotEmpty;
    return Stack(
      children: [
        GestureDetector(
          onTap: () => _pickImage('signature'),
          child: Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: _isEditing
                      ? AppColors.primaryGreen
                      : Colors.grey.shade300),
              color: _isEditing ? Colors.white : Colors.grey[100],
            ),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child:
                        Image.file(File(_signaturePath!), fit: BoxFit.contain))
                : const Icon(Icons.gesture, color: Colors.grey),
          ),
        ),
        if (_isEditing && hasImage)
          Positioned(
            top: 5,
            right: 5,
            child: IconButton(
              icon: const Icon(Icons.cancel, color: Colors.red),
              onPressed: () => _confirmDeleteImage('signature', 'la Signature'),
            ),
          ),
      ],
    );
  }

  Widget _buildSquarePicker(String label, String? path, String type) {
    final bool hasImage = path != null && path.isNotEmpty;
    return Column(
      children: [
        Stack(
          children: [
            GestureDetector(
              onTap: () => _pickImage(type),
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: _isEditing
                              ? AppColors.primaryGreen
                              : Colors.grey.shade300),
                      color: _isEditing ? Colors.white : Colors.grey[100]),
                  child: hasImage
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(File(path), fit: BoxFit.cover))
                      : const Icon(Icons.image),
                ),
              ),
            ),
            if (_isEditing && hasImage)
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  icon: const Icon(Icons.remove_circle, color: Colors.red),
                  onPressed: () => _confirmDeleteImage(type, label),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }
}
