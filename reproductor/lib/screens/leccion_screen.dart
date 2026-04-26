import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../providers/auth_provider.dart';
import '../utils/constants.dart';

class LeccionScreen extends StatefulWidget {
  final int leccionId;
  final int cursoId;
  final String videoUrl;

  LeccionScreen({required this.leccionId, required this.cursoId, required this.videoUrl});

  @override
  _LeccionScreenState createState() => _LeccionScreenState();
}

class _LeccionScreenState extends State<LeccionScreen> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  bool _videoFinalizado = false;
  bool _notificado = false; // Para evitar que se envíe mil veces el progreso

  @override
  void initState() {
    super.initState();
    _setupVideo();
  }

  void _setupVideo() async {
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    
    try {
      await _videoController.initialize();
      _chewieController = ChewieController(
        videoPlayerController: _videoController,
        autoPlay: true,
        looping: false,
        showControls: true,
      );

      _videoController.addListener(() {
        // Detectamos si el video llegó al final
        if (_videoController.value.position >= _videoController.value.duration &&
            _videoController.value.duration != Duration.zero) {
          if (!_notificado) {
            setState(() {
              _videoFinalizado = true;
              _notificado = true;
            });
            _notificarProgreso(); // Se dispara automático al terminar el video
          }
        }
      });
      setState(() {});
    } catch (e) {
      print("Error inicializando video: $e");
    }
  }

  Future<void> _notificarProgreso() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    // CORRECCIÓN: La ruta debe coincidir con la de tu LeccionController
    final url = Uri.parse('$API_URL/lecciones/${widget.leccionId}/completar');
    
    try {
      final response = await http.post(
        url,
        headers: {'Authorization': 'Bearer ${auth.token}'},
        body: {
          'user_id': auth.userId.toString(), // CRUCIAL para que la barra avance
          'curso_id': widget.cursoId.toString()
        },
      );

      if (response.statusCode == 200) {
        print("--- PROGRESO GUARDADO EN LARAVEL ---");
      }
    } catch (e) {
      print("Error de red al notificar progreso: $e");
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Viendo Lección")),
      body: Column(
        children: [
          Container(
            color: Colors.black,
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: _chewieController != null 
                  ? Chewie(controller: _chewieController!) 
                  : Center(child: CircularProgressIndicator(color: Colors.purple)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Text(
                  _videoFinalizado ? "¡Felicidades! Lección completada." : "Disfruta el contenido",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20),
                if (_videoFinalizado)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: Size(double.infinity, 50)
                    ),
                    icon: Icon(Icons.arrow_forward, color: Colors.white),
                    label: Text("Continuar", style: TextStyle(color: Colors.white)),
                    onPressed: () {
                      // CERRAMOS ESTA PANTALLA Y VOLVEMOS A LA LISTA
                      // Al volver, la lista ejecutará el .then() y refrescará la barra
                      Navigator.pop(context); 
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}