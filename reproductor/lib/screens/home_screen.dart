// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';
import 'perfil_screen.dart';
import 'lecciones_list_screen.dart'; // Pantalla que listará los videos

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> _cursos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCursos();
  }

  Future<void> _fetchCursos() async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    final url = Uri.parse('$API_URL/cursos'); // Ruta en Laravel
    
    try {
      final response = await http.get(
        url, 
        headers: {'Authorization': 'Bearer $token'}
      );
      if (response.statusCode == 200) {
        setState(() {
          _cursos = json.decode(response.body);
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
      appBar: AppBar(
        title: Text('Cursos Disponibles'),
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PerfilScreen())),
          )
        ],
      ),
      body: _isLoading 
          ? Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 columnas
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: _cursos.length,
              itemBuilder: (context, index) {
                final curso = _cursos[index];
                return GestureDetector(
                  onTap: () {
                    // Navegar a la lista de lecciones del curso
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => LeccionesListScreen(cursoId: curso['id'], nombreCurso: curso['nombre'])
                    ));
                  },
                  child: Card(
                    elevation: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          // Aquí leemos la imagen que guardaste en BD
                          child: Image.network(
                            'https://snow-jackal-812500.hostingersite.com/storage/${curso['imagen']}',
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Icon(Icons.image, size: 50),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            curso['nombre'], 
                            style: TextStyle(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}