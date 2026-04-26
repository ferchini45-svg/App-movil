// lib/screens/registro_screen.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class RegistroScreen extends StatefulWidget {
  @override
  _RegistroScreenState createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

Future<void> _registrar() async {
    final url = Uri.parse('$API_URL/register');
    
    final response = await http.post(
      url, 
      // ¡AGREGAMOS ESTO PARA QUE LARAVEL NOS HABLE EN JSON!
      headers: {
        'Accept': 'application/json',
      },
      body: {
        'name': _nombreController.text,
        'email': _emailController.text,
        'password': _passwordController.text,
      }
    );

    print("Respuesta de Laravel: ${response.statusCode} - ${response.body}");

    if (response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registro exitoso. Inicia sesión.')));
      Navigator.pop(context);
    } else {
      // Aquí podemos leer el error exacto y mostrarlo (opcional por ahora)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al registrar. Revisa la consola.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Registro FAS CREW Academy')),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(controller: _nombreController, decoration: InputDecoration(labelText: 'Nombre completo')),
            SizedBox(height: 10),
            TextField(controller: _emailController, decoration: InputDecoration(labelText: 'Correo electrónico')),
            SizedBox(height: 10),
            TextField(controller: _passwordController, obscureText: true, decoration: InputDecoration(labelText: 'Contraseña')),
            SizedBox(height: 20),
            ElevatedButton(onPressed: _registrar, child: Text('Crear Cuenta')),
          ],
        ),
      ),
    );
  }
}