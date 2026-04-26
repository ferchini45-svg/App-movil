import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/auth_provider.dart';

class PerfilScreen extends StatefulWidget {
  @override
  _PerfilScreenState createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  File? _imagenSeleccionada;
  final _passwordController = TextEditingController();

  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imagenSeleccionada = File(pickedFile.path);
      });
      // Tip de ingeniería: Aquí implementarías el MultipartRequest hacia tu API en Hostinger
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imagen seleccionada (Simulación de carga)')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Obtenemos los datos del AuthProvider que corregimos antes
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Mi Perfil'),
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // Sección de Encabezado con Datos Reales
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _seleccionarImagen,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: _imagenSeleccionada != null 
                        ? FileImage(_imagenSeleccionada!) 
                        : null,
                    child: _imagenSeleccionada == null 
                        ? Icon(Icons.camera_alt, size: 40, color: Colors.white) 
                        : null,
                  ),
                ),
                SizedBox(height: 15),
                // Mostramos el nombre y correo del Provider
                Text(
                  auth.userName ?? 'Usuario FAS CREW',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  auth.userEmail ?? 'Sin correo registrado',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          
          SizedBox(height: 30),
          Divider(),

          // Configuración de la App
          ListTile(
            leading: Icon(Icons.brightness_6),
            title: Text('Modo Oscuro'),
            trailing: Switch(
              value: auth.isDarkMode,
              onChanged: (value) => auth.toggleTheme(),
            ),
          ),
          
          Divider(),
          
          // Actualización de Seguridad
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text('Seguridad', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Nueva Contraseña', 
              prefixIcon: Icon(Icons.lock_outline),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))
            ),
          ),
          SizedBox(height: 15),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
            onPressed: () {
              // Aquí iría el http.post a /api/perfil/update-password
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Contraseña actualizada correctamente'))
              );
              _passwordController.clear();
            },
            child: Text('Guardar Nueva Contraseña'),
          ),

          SizedBox(height: 40),

          // BOTÓN DE CERRAR SESIÓN (Obligatorio)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.red),
              padding: EdgeInsets.symmetric(vertical: 15),
            ),
            icon: Icon(Icons.logout, color: Colors.red),
            label: Text('Cerrar Sesión', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            onPressed: () async {
              // Mostramos un diálogo de confirmación rápido
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('¿Cerrar sesión?'),
                  content: Text('Tendrás que ingresar tus credenciales de nuevo.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancelar')),
                    TextButton(
                      onPressed: () async {
                        await auth.logout();
                        // Limpiamos el historial de rutas y mandamos al login
                        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                      }, 
                      child: Text('Sí, salir', style: TextStyle(color: Colors.red))
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}