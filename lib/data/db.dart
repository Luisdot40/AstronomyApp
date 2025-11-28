import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/observation.dart';
import '../models/profile.dart';

class DB {
  static Database? _db;

  static Future<Database> _open() async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'cielo_obs.db');

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE observacion(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL,
            fecha_hora TEXT NOT NULL,
            lat REAL,
            lng REAL,
            ubicacion_texto TEXT,
            duracion_seg INTEGER,
            categoria TEXT NOT NULL,
            condiciones_cielo TEXT NOT NULL,
            descripcion TEXT NOT NULL,
            foto_path TEXT,
            audio_path TEXT,
            creado_en TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE perfil(
            id INTEGER PRIMARY KEY,
            nombre TEXT NOT NULL,
            apellido TEXT NOT NULL,
            matricula TEXT NOT NULL,
            foto_path TEXT,
            frase TEXT NOT NULL
          )
        ''');

        // inserta perfil vacío por defecto (id=1)
        await db.insert('perfil', {
          'id': 1,
          'nombre': '',
          'apellido': '',
          'matricula': '',
          'foto_path': null,
          'frase': '“Mirar arriba es el primer paso para comprender.”',
        });
      },
    );
    return _db!;
  }

  // ---------- Observaciones ----------
  static Future<int> insertObservation(Observation o) async {
    final db = await _open();
    return db.insert('observacion', o.toMap());
  }

  static Future<List<Observation>> getObservations({
    String? categoria,
    DateTime? desde,
    DateTime? hasta,
    String? lugarTextoLike,
  }) async {
    final db = await _open();
    final where = <String>[];
    final args = <dynamic>[];

    if (categoria != null && categoria.isNotEmpty) {
      where.add('categoria = ?');
      args.add(categoria);
    }
    if (desde != null) {
      where.add('fecha_hora >= ?');
      args.add(desde.toIso8601String());
    }
    if (hasta != null) {
      where.add('fecha_hora <= ?');
      args.add(hasta.toIso8601String());
    }
    if (lugarTextoLike != null && lugarTextoLike.isNotEmpty) {
      where.add('ubicacion_texto LIKE ?');
      args.add('%$lugarTextoLike%');
    }

    final rows = await db.query(
      'observacion',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: where.isEmpty ? null : args,
      orderBy: 'id DESC',
    );
    return rows.map((m) => Observation.fromMap(m)).toList();
  }

  static Future<Observation?> getObservation(int id) async {
    final db = await _open();
    final rows = await db.query('observacion', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Observation.fromMap(rows.first);
  }

  static Future<int> deleteObservation(int id) async {
    final db = await _open();
    return db.delete('observacion', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> wipeAll() async {
    final db = await _open();
    await db.delete('observacion');
    // opcional: resetear perfil
    return 1;
  }

  // ---------- Perfil ----------
  static Future<Profile> getProfile() async {
    final db = await _open();
    final rows = await db.query('perfil', where: 'id = 1');
    return Profile.fromMap(rows.first);
  }

  static Future<int> updateProfile(Profile p) async {
    final db = await _open();
    return db.update('perfil', p.toMap(), where: 'id = ?', whereArgs: [1]);
  }
}
