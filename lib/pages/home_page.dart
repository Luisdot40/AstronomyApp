import 'package:flutter/material.dart';
import '../data/db.dart';
import '../models/observation.dart';
import 'add_observation_page.dart';
import 'observation_detail_page.dart';
import 'about_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _filterLugar = TextEditingController();

  List<Observation> _all = [];
  List<Observation> _view = [];
  String _filterCategoria = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await DB.getObservations();
    setState(() {
      _all = rows;
    });
    _applyFilters();
  }

  // --- FILTROS ---
  void _applyFilters() {
    String txt = _filterLugar.text.trim().toLowerCase();
    String cat = _filterCategoria;

    setState(() {
      _view = _all.where((o) {
        final matchLugar =
            txt.isEmpty || (o.ubicacionTexto ?? '').toLowerCase().contains(txt);

        final matchCat = cat.isEmpty || o.categoria == cat;

        return matchLugar && matchCat;
      }).toList();
    });
  }

  // --- BORRAR TODO ---
  Future<void> _deleteAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Borrar todo"),
        content: const Text(
            "¿Seguro que deseas eliminar todas las observaciones? Esta acción no se puede deshacer."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text("Eliminar")),
        ],
      ),
    );

    if (ok == true) {
      await DB.wipeAll();
      await _load();
    }
  }

  // --- TARJETAS ---
  Widget _buildCard(Observation o) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ObservationDetailPage(observation: o)),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icono circular por categoría
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.grey.shade300,
                child: Icon(
                  _iconFromCategory(o.categoria),
                  color: Colors.white,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              // Texto principal
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o.titulo,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${o.fechaHoraIso.split('T').first} • ${o.ubicacionTexto ?? 'Sin lugar especificado'}",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 6,
                      children: [
                        _chip(o.categoria),
                        _chip(o.condicionesCielo),
                      ],
                    )
                  ],
                ),
              ),

              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFromCategory(String c) {
    switch (c) {
      case 'Astronomía':
        return Icons.star;
      case 'Aves':
        return Icons.bug_report;
      case 'Aeronave/Objeto artificial':
        return Icons.airplanemode_active;
      default:
        return Icons.cloud;
    }
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Colors.black87),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f4f7),

      appBar: AppBar(
        backgroundColor: const Color(0xff0b3d91),
        foregroundColor: Colors.white,
        title: const Text('Observaciones del Cielo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _deleteAll,
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final ok = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddObservationPage()),
          );
          if (ok == true) _load();
        },
        backgroundColor: const Color(0xff0b3d91),
        label: const Text("Nueva"),
        icon: const Icon(Icons.add),
      ),

      body: Column(
        children: [
          const SizedBox(height: 12),

          // -------- FILTROS --------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // FILTRO POR TEXTO / LUGAR
                Expanded(
                  child: TextField(
                    controller: _filterLugar,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.place_outlined),
                      hintText: 'Buscar por lugar...',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (_) => _applyFilters(),
                  ),
                ),

                const SizedBox(width: 8),

                // -------- FILTRO POR CATEGORÍA (ARREGLADO) --------
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _filterCategoria,
                      dropdownColor: Colors.white,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                      ),
                      icon: const Icon(Icons.arrow_drop_down),
                      items: const [
                        DropdownMenuItem(value: '', child: Text('Todas')),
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
                      onChanged: (v) {
                        setState(() {
                          _filterCategoria = v ?? '';
                          _applyFilters();
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // -------- LISTA --------
          Expanded(
            child: _view.isEmpty
                ? const Center(
                    child: Text(
                      "No hay observaciones registradas.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: _view.length,
                    itemBuilder: (_, i) => _buildCard(_view[i]),
                  ),
          ),
        ],
      ),
    );
  }
}
