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
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => LeccionScreen(
                      leccionId: leccion['id'], 
                      cursoId: widget.cursoId, 
                      // Asegúrate de que la ruta del video en tu BD sea correcta
                      videoUrl: 'https://snow-jackal-812500.hostingersite.com/storage/${leccion['video']}'
                    )
                  ));
                },
              );
            },
          ),
    );
  }
}