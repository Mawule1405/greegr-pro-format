import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  static Database? _database;

  DBHelper._internal();
  factory DBHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 't_pro_format.db');
    return await openDatabase(
      path,
      version: 5, // PASSAGE À LA VERSION 5
      onCreate: (db, version) async {
        // Table Articles
        await db.execute('''
          CREATE TABLE articles(
            id TEXT PRIMARY KEY,
            designation TEXT,
            prixUnitaire REAL
          )
        ''');

        // Table Clients
        await db.execute('''
          CREATE TABLE clients(
            id TEXT PRIMARY KEY,
            name TEXT,
            phoneNumber TEXT
          )
        ''');

        // Table Factures (AJOUT DU CHAMP STATUS ICI)
        await db.execute('''
          CREATE TABLE factures(
            id TEXT PRIMARY KEY,
            number TEXT,
            title TEXT,
            date TEXT,
            totalAchat REAL,
            mainDoeuvre REAL,
            clientId TEXT,
            status TEXT DEFAULT 'Brouillon',
            isProforma INTEGER DEFAULT 0, -- 0 = FActure, 1 = Pro forma
            FOREIGN KEY (clientId) REFERENCES clients (id)
          )
        ''');

        // Table Achats
        await db.execute('''
          CREATE TABLE achats(
            id TEXT PRIMARY KEY,
            quantite INTEGER,
            prixUnitaire REAL,
            factureId TEXT,
            articleId TEXT,
            FOREIGN KEY (factureId) REFERENCES factures (id) ON DELETE CASCADE,
            FOREIGN KEY (articleId) REFERENCES articles (id)
          )
        ''');

        // Table Company
        await db.execute('''
          CREATE TABLE company(
            id INTEGER PRIMARY KEY CHECK (id = 1),
            name TEXT,
            subtitle TEXT,
            description TEXT, 
            managerName TEXT,
            phone TEXT,
            address TEXT,
            countryCode TEXT,
            logoPath TEXT,
            signaturePath TEXT, 
            headerImage1 TEXT,
            headerImage2 TEXT,
            primaryColor TEXT, 
            secondaryColor TEXT 
          )
        ''');
      },
      // GESTION DE LA MIGRATION POUR LES ANCIENS UTILISATEURS
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 5) {
          await db.execute(
              "ALTER TABLE factures ADD COLUMN status TEXT DEFAULT 'Brouillon'");
          print(
              "Base de données migrée vers la version 5 : Ajout de la colonne status");
        }
        if (oldVersion < 6) {
          await db.execute(
              "ALTER TABLE factures ADD COLUMN isProforma INTEGER DEFAULT 0");
          print(
              "Base de données migrée vers la version 6 : Ajout de isProforma");
        }
      },
    );
  }
}
