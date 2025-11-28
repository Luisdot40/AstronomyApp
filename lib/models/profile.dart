class Profile {
  int id;              // siempre 1
  String nombre;
  String apellido;
  String matricula;    // ej: 2017-5551
  String? fotoPath;    // opcional
  String frase;

  Profile({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.matricula,
    this.fotoPath,
    required this.frase,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'nombre': nombre,
    'apellido': apellido,
    'matricula': matricula,
    'foto_path': fotoPath,
    'frase': frase,
  };

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
    id: m['id'] as int,
    nombre: m['nombre'] as String,
    apellido: m['apellido'] as String,
    matricula: m['matricula'] as String,
    fotoPath: m['foto_path'] as String?,
    frase: m['frase'] as String,
  );
}
