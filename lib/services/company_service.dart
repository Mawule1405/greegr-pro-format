import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/company.dart';
import '../repositories/company_repository.dart';

class CompanyService {
  final CompanyRepository _repository = CompanyRepository();

  // RÉCUPÉRER le profil via le repository
  Future<Company?> getCompanyProfile() async {
    return await _repository.getCompany();
  }

  // TRAITER et ENREGISTRER le profil
  Future<bool> updateCompanyProfile(Company company) async {
  try {
    String finalLogoPath = await _saveImageLocally(company.logoPath, 'logo');
    String finalHeader1 = await _saveImageLocally(company.headerImage1, 'header1');
    String finalHeader2 = await _saveImageLocally(company.headerImage2, 'header2');
    String finalSignature = await _saveImageLocally(company.signaturePath, 'signature');

    final updatedCompany = Company(
      id: 1,
      name: company.name,
      subtitle: company.subtitle,
      description: company.description,
      managerName: company.managerName,
      phone: company.phone,
      address: company.address,
      countryCode: company.countryCode,
      logoPath: finalLogoPath,
      signaturePath: finalSignature,
      headerImage1: finalHeader1,
      headerImage2: finalHeader2,
      primaryColor: company.primaryColor,
      secondaryColor: company.secondaryColor,
    );

    await _repository.upsertCompany(updatedCompany);
    return true;
  } catch (e) {
    
    return false;
  }
}
  // LOGIQUE PRIVÉE : Sauvegarde locale des fichiers
  Future<String> _saveImageLocally(String sourcePath, String prefix) async {
    if (sourcePath.isEmpty) return "";

    // Si l'image est déjà dans le stockage interne, on ne la recopie pas
    if (sourcePath.contains('app_flutter') || sourcePath.contains('com.example')) {
      return sourcePath;
    }

    try {
      final directory = await getApplicationDocumentsDirectory();
      final extension = p.extension(sourcePath);
      final fileName = "${prefix}_${DateTime.now().millisecondsSinceEpoch}$extension";
      final String targetPath = p.join(directory.path, fileName);

      File sourceFile = File(sourcePath);
      if (await sourceFile.exists()) {
        await sourceFile.copy(targetPath);
        return targetPath;
      }
    } catch (e) {
      print("Erreur lors de la copie de l'image $prefix: $e");
    }
    return sourcePath;
  }

  Future<void> clearProfile() async {
    await _repository.deleteCompany();
  }
}