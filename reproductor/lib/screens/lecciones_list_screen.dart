// lib/screens/lecciones_list_screen.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';
import 'leccion_screen.dart'; // El reproductor de video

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

  @override
  void initState() {
    super.initState();
    _fetchLecciones();
  }

  Future<void> _fetchLecciones() async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    final url = Uri.parse('$API_URL/cursos/${widget.cursoId}/lecciones');
    
    try {
      final response = await http.get(url, headers: {'Authorization': 'Bearer $token'});
      if (response.statusCode == 200) {
        setState(() {
          _lecciones = json.decode(response.body);
          _isLoading = false;
        });
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.nombreCurso)),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator())
        : ListView.builder(
            itemCount: _lecciones.length,
            itemBuilder: (context, index) {
              final leccion = _lecciones[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${leccion['orden']}')),
                title: Text(leccion['titulo']),
                trailing: Icon(Icons.play_circle_fill, color: Colors.blue),
                onTap: () {
                  // EXPLICACIÓN TÉCNICA:
                  // La URL debe incluir la ruta completa de Hostinger: /educacion-online/public/storage/
                  final String videoFullUrl = 'https://snow-jackal-812500.hostingersite.com/educacion-online/public/storage/${leccion['video']}';
                  
                  print('DEBUG VIDEO URL: $videoFullUrl'); // Revisa esto en tu consola

                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => LeccionScreen(
                      leccionId: leccion['id'], 
                      cursoId: widget.cursoId, 
                      // Pasamos la URL corregida
                      videoUrl: videoFullUrl
                    )
                  ));
                },
              );
            },
          ),
    );
  }


  // Función para mostrar el diálogo de calificación
void _mostrarDialogoCalificacion(BuildContext context, int cursoId) {
  int estrellas = 5;
  final TextEditingController _comentarioController = TextEditingController();

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Calificar Curso'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('¿Qué te pareció el curso?'),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) => IconButton(
              icon: Icon(Icons.star, color: index < estrellas ? Colors.amber : Colors.grey),
              onPressed: () => setState(() => estrellas = index + 1), // Necesitarás un StatefulBuilder
            )),
          ),
          TextField(
            controller: _comentarioController,
            decoration: InputDecoration(hintText: 'Escribe un comentario...'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancelar')),
        ElevatedButton(
          onPressed: () async {
            // Enviar a Laravel vía API
            final response = await http.post(
              Uri.parse('$API_URL/cursos/$cursoId/calificar'),
              body: {
                'user_id': Provider.of<AuthProvider>(context, listen: false).userId.toString(),
                'estrellas': estrellas.toString(),
                'comentario': _comentarioController.text,
              }
            );
            if (response.statusCode == 200) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('¡Gracias por tu reseña!')));
            }
          }, 
          child: Text('Enviar')
        ),
      ],
    ),
  );
}
}