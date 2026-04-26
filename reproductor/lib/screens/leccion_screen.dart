// lib/screens/leccion_screen.dart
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

  @override
  void initState() {
    super.initState();
    _setupVideo();
  }

  void _setupVideo() async {
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    await _videoController.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: true,
      allowPlaybackSpeedChanging: false,
      showControls: true,
    );

    _videoController.addListener(() {
      if (_videoController.value.position >= _videoController.value.duration) {
        if (!_videoFinalizado) {
          setState(() => _videoFinalizado = true);
          _notificarProgreso();
        }
      }
    });
    setState(() {});
  }

  Future<void> _notificarProgreso() async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    final url = Uri.parse('$API_URL/progreso');
    
    await http.post(
      url,
      headers: {'Authorization': 'Bearer $token'},
      body: {
        'leccion_id': widget.leccionId.toString(),
        'curso_id': widget.cursoId.toString()
      },
    );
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
      appBar: AppBar(title: Text("Lección")),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _chewieController != null 
                ? Chewie(controller: _chewieController!) 
                : Center(child: CircularProgressIndicator()),
          ),
          if (_videoFinalizado)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Siguiente lección desbloqueada"),
              ),
            ),
        ],
      ),
    );
  }
}