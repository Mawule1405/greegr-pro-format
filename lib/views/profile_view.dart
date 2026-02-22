import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
  final TextEditingController _managerController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();

  String? _logoPath;
  String? _header1Path;
  String? _header2Path;

  bool _isLoading = true;
  bool _isEditing = false; // Gère l'état de modification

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
        _managerController.text = company.managerName;
        _phoneController.text = company.phone;
        _countryController.text = company.countryCode;
        _logoPath = company.logoPath;
        _header1Path = company.headerImage1;
        _header2Path = company.headerImage2;
      });
    }
    setState(() => _isLoading = false);
  }

  Future<void> _pickImage(String type) async {
    if (!_isEditing) return; // Désactive le clic si pas en mode édition
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        if (type == 'logo') _logoPath = pickedFile.path;
        if (type == 'h1') _header1Path = pickedFile.path;
        if (type == 'h2') _header2Path = pickedFile.path;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final newCompany = Company(
        name: _nameController.text,
        subtitle: _subtitleController.text,
        managerName: _managerController.text,
        phone: _phoneController.text,
        countryCode: _countryController.text,
        logoPath: _logoPath ?? "",
        headerImage1: _header1Path ?? "",
        headerImage2: _header2Path ?? "",
      );

      final success = await _companyService.updateCompanyProfile(newCompany);
      if (success) {
        setState(() => _isEditing = false); // Repasse en mode lecture
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Profil mis à jour avec succès !"),
              backgroundColor: AppColors.primaryGreen),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_isEditing) {
            _saveProfile();
          } else {
            setState(() => _isEditing = true);
          }
        },
        backgroundColor: _isEditing ? Colors.blue : AppColors.primaryGreen,
        child: Icon(_isEditing ? Icons.save : Icons.edit, color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // --- LOGO EN HAUT (CENTRE) ---
              Center(
                child: GestureDetector(
                  onTap: () => _pickImage('logo'),
                  child: Stack(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                              color: AppColors.primaryGreen, width: 2),
                          image: _logoPath != null && _logoPath!.isNotEmpty
                              ? DecorationImage(
                                  image: FileImage(File(_logoPath!)),
                                  fit: BoxFit.cover)
                              : null,
                        ),
                        child: _logoPath == null || _logoPath!.isEmpty
                            ? const Icon(Icons.business,
                                size: 60, color: Colors.grey)
                            : null,
                      ),
                      if (_isEditing)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                                color: AppColors.primaryGreen,
                                shape: BoxShape.circle),
                            child: const Icon(Icons.camera_alt,
                                color: Colors.white, size: 20),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // --- FORMULAIRE ---
              _buildTextField(
                  _nameController, "Nom de l'entreprise", Icons.business),
              _buildTextField(
                  _subtitleController, "Slogan / Sous-titre", Icons.subtitles),
              _buildTextField(
                  _managerController, "Nom du Responsable", Icons.person),

              Row(
                children: [
                  Expanded(
                      flex: 1,
                      child: _buildTextField(
                          _countryController, "Pays", Icons.flag)),
                  const SizedBox(width: 10),
                  Expanded(
                      flex: 3,
                      child: _buildTextField(
                          _phoneController, "Téléphone", Icons.phone)),
                ],
              ),

              const SizedBox(height: 25),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("Images d'entête (Carrés PDF)",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen)),
              ),
              const SizedBox(height: 15),

              // --- IMAGES CARRÉES CÔTE À CÔTE ---
              Row(
                children: [
                  Expanded(
                      child: _buildSquareImageSelector(
                          "Entête 1", _header1Path, 'h1')),
                  const SizedBox(width: 15),
                  Expanded(
                      child: _buildSquareImageSelector(
                          "Entête 2", _header2Path, 'h2')),
                ],
              ),
              const SizedBox(height: 100), // Espace pour le FAB
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        enabled: _isEditing, // Grisé si pas en mode édition
        style: TextStyle(
            color: _isEditing ? AppColors.textDark : Colors.grey[700]),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon,
              color: _isEditing ? AppColors.primaryGreen : Colors.grey),
          filled: !_isEditing,
          fillColor: _isEditing ? Colors.transparent : Colors.grey[100],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
        validator: (value) => value!.isEmpty ? "Champ requis" : null,
      ),
    );
  }

  Widget _buildSquareImageSelector(String label, String? path, String type) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => _pickImage(type),
          child: AspectRatio(
            aspectRatio: 1, // Force le carré
            child: Container(
              decoration: BoxDecoration(
                color: _isEditing ? Colors.white : Colors.grey[100],
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                    color: _isEditing
                        ? AppColors.primaryGreen.withOpacity(0.5)
                        : Colors.grey.shade300),
              ),
              child: path != null && path.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.file(File(path), fit: BoxFit.cover),
                    )
                  : Icon(Icons.add_photo_alternate_outlined,
                      size: 40,
                      color: _isEditing ? AppColors.primaryGreen : Colors.grey),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
