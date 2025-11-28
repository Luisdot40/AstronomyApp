import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:geolocator/geolocator.dart';

import '../data/storage_service.dart';
import '../data/db.dart';
import '../models/observation.dart';

class AddObservationPage extends StatefulWidget {
  const AddObservationPage({super.key});

  @override
  State<AddObservationPage> createState() => _AddObservationPageState();
}

class _AddObservationPageState extends State<AddObservationPage> {
  final _form = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _ubicacionTexto = TextEditingController();
  final _duracion = TextEditingController();
  final _descripcion = TextEditingController();

  String? _categoria;
  String? _condiciones;
  double? _lat;
  double? _lng;

  File? _foto;
  String? _audioPath;

  final _picker = ImagePicker();
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();

  /// Nuevo: estado interno para saber si estamos grabando
  bool _isRecording = false;

  @override
  void dispose() {
    _titulo.dispose();
    _ubicacionTexto.dispose();
    _duracion.dispose();
    _descripcion.dispose();
    _player.dispose();
    super.dispose();
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  Future<void> _tomarFoto() async {
    final x = await _picker.pickImage(source: ImageSource.camera);
    if (x == null) return;
    final saved = await StorageService.saveFileCopy(File(x.path));
    setState(() => _foto = File(saved));
  }

  Future<void> _grabarAudio() async {
    // Pedir / comprobar permisos
    if (await _recorder.hasPermission() == false) {
      // En Android pedirá el permiso en tiempo de ejecución
      return;
    }

    // Si YA está grabando -> detener y guardar path
    if (_isRecording) {
      final path = await _recorder.stop();
      if (path != null) {
        _audioPath = path;
      }
      setState(() {
        _isRecording = false;
      });
    } else {
      // Si NO está grabando -> empezar nueva grabación
      final dir = await StorageService.appMediaDir();
      final file = '$dir/obs_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(), path: file);
      setState(() {
        _isRecording = true;
      });
    }
  }

  Future<void> _playAudio() async {
    if (_audioPath == null) return;
    await _player.stop();
    await _player.play(DeviceFileSource(_audioPath!));
  }

  Future<void> _capturarGPS() async {
    final perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      final p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied ||
          p == LocationPermission.deniedForever) return;
    }
    final pos =
        await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _lat = pos.latitude;
      _lng = pos.longitude;
    });
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;

    final o = Observation(
      titulo: _titulo.text.trim(),
      fechaHoraIso: DateTime.now().toIso8601String(),
      lat: _lat,
      lng: _lng,
      ubicacionTexto:
          _ubicacionTexto.text.trim().isEmpty ? null : _ubicacionTexto.text.trim(),
      duracionSeg: _duracion.text.trim().isEmpty
          ? null
          : int.tryParse(_duracion.text.trim()),
      categoria: _categoria ?? 'Fenómeno atmosférico',
      condicionesCielo: _condiciones ?? 'despejado',
      descripcion: _descripcion.text.trim(),
      fotoPath: _foto?.path,
      audioPath: _audioPath,
      creadoEn: DateTime.now().toIso8601String(),
    );

    await DB.insertObservation(o);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1E3D),
        foregroundColor: Colors.white,
        title: const Text('Nueva observación'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Form(
            key: _form,
            child: ListView(
              children: [
                // ---------- Sección: Info básica ----------
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Información básica',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _titulo,
                          decoration: const InputDecoration(
                            labelText: 'Título',
                            prefixIcon: Icon(Icons.auto_awesome),
                            border: OutlineInputBorder(),
                          ),
                          validator: _req,
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'Categoría',
                            border: OutlineInputBorder(),
                          ),
                          value: _categoria,
                          items: const [
                            DropdownMenuItem(
                              value: 'Fenómeno atmosférico',
                              child: Text('Fenómeno atmosférico'),
                            ),
                            DropdownMenuItem(
                              value: 'Astronomía',
                              child: Text('Astronomía'),
                            ),
                            DropdownMenuItem(
                              value: 'Aves',
                              child: Text('Aves'),
                            ),
                            DropdownMenuItem(
                              value: 'Aeronave/Objeto artificial',
                              child: Text('Aeronave/Objeto artificial'),
                            ),
                          ],
                          onChanged: (v) => setState(() => _categoria = v),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'Condiciones del cielo',
                            border: OutlineInputBorder(),
                          ),
                          value: _condiciones,
                          items: const [
                            DropdownMenuItem(
                              value: 'despejado',
                              child: Text('Despejado'),
                            ),
                            DropdownMenuItem(
                              value: 'nublado',
                              child: Text('Nublado'),
                            ),
                            DropdownMenuItem(
                              value: 'bruma',
                              child: Text('Bruma'),
                            ),
                            DropdownMenuItem(
                              value: 'lluvia ligera',
                              child: Text('Lluvia ligera'),
                            ),
                          ],
                          onChanged: (v) => setState(() => _condiciones = v),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _duracion,
                          decoration: const InputDecoration(
                            labelText: 'Duración (segundos, opcional)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ---------- Sección: Ubicación ----------
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ubicación',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _ubicacionTexto,
                                decoration: const InputDecoration(
                                  labelText: 'Ubicación (texto si no hay GPS)',
                                  hintText: 'Sector / municipio / provincia',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: _capturarGPS,
                              icon: const Icon(Icons.gps_fixed),
                              label: const Text('GPS'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF415A77),
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        if (_lat != null && _lng != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'GPS: ${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ---------- Sección: Descripción ----------
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Descripción',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _descripcion,
                          decoration: const InputDecoration(
                            labelText: 'Descripción detallada',
                            alignLabelWithHint: true,
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 5,
                          validator: _req,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ---------- Sección: Multimedia ----------
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Multimedia',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Foto
                        _foto != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _foto!,
                                  height: 170,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Container(
                                height: 170,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: Colors.grey[200],
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.photo_camera_outlined,
                                    size: 40,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: _tomarFoto,
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Tomar foto (opcional)'),
                        ),
                        const Divider(height: 24),
                        // Audio
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: _grabarAudio,
                              icon: Icon(
                                _isRecording ? Icons.stop : Icons.mic,
                              ),
                              label: Text(
                                _isRecording
                                    ? 'Detener grabación'
                                    : 'Grabar / Detener',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF415A77),
                                foregroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            if (_audioPath != null)
                              OutlinedButton.icon(
                                onPressed: _playAudio,
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Reproducir'),
                              ),
                          ],
                        ),
                        if (_audioPath != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'Audio listo: $_audioPath',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                FilledButton.icon(
                  onPressed: _guardar,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar observación'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0B1E3D),
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
