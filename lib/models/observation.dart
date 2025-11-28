class Observation {
  int? id;
  String titulo;
  String fechaHoraIso;     // ISO-8601 simple: DateTime.now().toIso8601String()
  double? lat;
  double? lng;
  String? ubicacionTexto;  // si no hay GPS
  int? duracionSeg;        // en segundos (o minutos*60)
  String categoria;        // “Fenómeno atmosférico”, “Astronomía”, “Aves”, “Aeronave/Objeto…”
  String condicionesCielo; // “despejado”, “nublado”, “bruma”, etc.
  String descripcion;
  String? fotoPath;        // ruta local (opcional)
  String? audioPath;       // ruta local (opcional)
  String creadoEn;         // ISO-8601

  Observation({
    this.id,
    required this.titulo,
    required this.fechaHoraIso,
    this.lat,
    this.lng,
    this.ubicacionTexto,
    this.duracionSeg,
    required this.categoria,
    required this.condicionesCielo,
    required this.descripcion,
    this.fotoPath,
    this.audioPath,
    required this.creadoEn,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'titulo': titulo,
    'fecha_hora': fechaHoraIso,
    'lat': lat,
    'lng': lng,
    'ubicacion_texto': ubicacionTexto,
    'duracion_seg': duracionSeg,
    'categoria': categoria,
    'condiciones_cielo': condicionesCielo,
    'descripcion': descripcion,
    'foto_path': fotoPath,
    'audio_path': audioPath,
    'creado_en': creadoEn,
  };

  factory Observation.fromMap(Map<String, dynamic> m) => Observation(
    id: m['id'] as int?,
    titulo: m['titulo'] as String,
    fechaHoraIso: m['fecha_hora'] as String,
    lat: m['lat'] as double?,
    lng: m['lng'] as double?,
    ubicacionTexto: m['ubicacion_texto'] as String?,
    duracionSeg: m['duracion_seg'] as int?,
    categoria: m['categoria'] as String,
    condicionesCielo: m['condiciones_cielo'] as String,
    descripcion: m['descripcion'] as String,
    fotoPath: m['foto_path'] as String?,
    audioPath: m['audio_path'] as String?,
    creadoEn: m['creado_en'] as String,
  );
}
