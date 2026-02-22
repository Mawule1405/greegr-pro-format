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
    String path = join(await getDatabasesPath(), 'geegr_pro.db');
    return await openDatabase(
      path,
      version: 2,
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

        // Table Factures
        await db.execute('''
          CREATE TABLE factures(
            id TEXT PRIMARY KEY,
            number TEXT,
            title TEXT,
            date TEXT,
            totalAchat REAL,
            mainDoeuvre REAL,
            clientId TEXT,
            FOREIGN KEY (clientId) REFERENCES clients (id)
          )
        ''');

        // Table Achats (Lignes de facture)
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

        // --- NOUVELLE TABLE : Company ---
        await db.execute('''
          CREATE TABLE company(
            id INTEGER PRIMARY KEY CHECK (id = 1), -- Force une seule ligne
            name TEXT,
            subtitle TEXT,
            managerName TEXT,
            phone TEXT,
            countryCode TEXT,
            logoPath TEXT,
            headerImage1 TEXT,
            headerImage2 TEXT
          )
        ''');
      },
    );
  }
}
