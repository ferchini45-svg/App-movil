import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart'; // Para el PDF del diploma
import '../providers/auth_provider.dart';
import '../utils/constants.dart';
import 'leccion_screen.dart';

class LeccionesListScreen extends StatefulWidget {
  final int cursoId;
  final String nombreCurso;

  LeccionesListScreen({required this.cursoId, required this.nombreCurso});

  @override
  _LeccionesListScreenState createState() => _LeccionesListScreenState();
}

class _LeccionesListScreenState extends State<LeccionesListScreen> {
  List<dynamic> _lecciones = [];
  bool _isLoading = true;
  double _porcentajeProgreso = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchLecciones();
  }

  Future<void> _fetchLecciones() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    // Agregamos user_id a la consulta para que el backend calcule el progreso
    final url = Uri.parse('$API_URL/cursos/${widget.cursoId}/lecciones?user_id=${auth.userId}');
    
    try {
      final response = await http.get(url, headers: {'Authorization': 'Bearer ${auth.token}'});
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _lecciones = data; // Asumiendo que el backend manda la lista de lecciones
          
          // Lógica de ingeniería: Calcular progreso localmente si el backend no lo manda
          int completadas = _lecciones.where((l) => l['completado'] == true || l['completado'] == 1).length;
          _porcentajeProgreso = _lecciones.isEmpty ? 0 : (completadas / _lecciones.length) * 100;
          
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetch: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.nombreCurso),
        actions: [
          if (_porcentajeProgreso == 100)
            IconButton(
              icon: Icon(Icons.workspace_premium, color: Colors.amber),
              onPressed: () => _mostrarDialogoCalificacion(context, widget.cursoId),
            )
        ],
      ),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator())
        : Column(
            children: [
              // --- BARRA DE PROGRESO ---
              Container(
                padding: EdgeInsets.all(16),
                color: Colors.blue.withOpacity(0.1),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Tu avance", style: TextStyle(fontWeight: FontWeight.bold)),
                        Text("${_porcentajeProgreso.toInt()}%"),
                      ],
                    ),
                    SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: _porcentajeProgreso / 100,
                      backgroundColor: Colors.grey[300],
                      color: _porcentajeProgreso == 100 ? Colors.green : Colors.blue,
                      minHeight: 10,
                    ),
                    if (_porcentajeProgreso == 100) ...[
  SizedBox(height: 10),
  ElevatedButton.icon(
    style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[700]),
    icon: Icon(Icons.workspace_premium, color: Colors.white),
    label: Text("Descargar Reconocimiento", style: TextStyle(color: Colors.white)),
    onPressed: () async {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final String urlCertificado = 'https://snow-jackal-812500.hostingersite.com/educacion-online/public/api/certificado/${widget.cursoId}?user_id=${auth.userId}';
      
      final Uri _url = Uri.parse(urlCertificado);

      try {
        // Forzamos la apertura en el navegador externo del celular
        if (await canLaunchUrl(_url)) {
          await launchUrl(
            _url,
            mode: LaunchMode.externalApplication,
          );
        } else {
          throw 'No se pudo abrir la URL';
        }
      } catch (e) {
        print("Error al abrir certificado: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Usa este link en Chrome: $urlCertificado'))
        );
      }
    },
  )
]
                  ],
                ),
              ),
              // --- LISTA DE LECCIONES ---
              Expanded(
                child: ListView.builder(
                  itemCount: _lecciones.length,
                  itemBuilder: (context, index) {
                    final leccion = _lecciones[index];
                    bool esCompletada = leccion['completado'] == true || leccion['completado'] == 1;
                    
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: esCompletada ? Colors.green : Colors.blue,
                        child: Icon(esCompletada ? Icons.check : Icons.play_arrow, color: Colors.white),
                      ),
                      title: Text(leccion['titulo']),
                      subtitle: Text("Lección ${leccion['orden']}"),
                      onTap: () {
                        final String videoFullUrl = 'https://snow-jackal-812500.hostingersite.com/educacion-online/public/storage/${leccion['video']}';
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => LeccionScreen(
                            leccionId: leccion['id'], 
                            cursoId: widget.cursoId, 
                            videoUrl: videoFullUrl
                          )
                        )).then((_) => _fetchLecciones()); // Refrescar al volver
                      },
                    );
                  },
                ),
              ),
            ],
          ),
    );
  }

  void _mostrarDialogoCalificacion(BuildContext context, int cursoId) {
    int estrellasSeleccionadas = 5;
    final TextEditingController _comentarioController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder( // Necesario para que las estrellas cambien de color al click
        builder: (context, setDialogState) => AlertDialog(
          title: Text('¡Curso Terminado!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Califica tu experiencia en FAS CREW:'),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) => IconButton(
                  icon: Icon(
                    index < estrellasSeleccionadas ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 30,
                  ),
                  onPressed: () => setDialogState(() => estrellasSeleccionadas = index + 1),
                )),
              ),
              TextField(
                controller: _comentarioController,
                decoration: InputDecoration(hintText: 'Comentario (opcional)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Omitir')),
            ElevatedButton(
              onPressed: () async {
                final response = await http.post(
                  Uri.parse('$API_URL/cursos/$cursoId/calificar'),
                  body: {
                    'user_id': Provider.of<AuthProvider>(context, listen: false).userId.toString(),
                    'estrellas': estrellasSeleccionadas.toString(),
                    'comentario': _comentarioController.text,
                  }
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('¡Reseña enviada!')));
              }, 
              child: Text('Enviar Calificación')
            ),
          ],
        ),
      ),
    );
  }
}