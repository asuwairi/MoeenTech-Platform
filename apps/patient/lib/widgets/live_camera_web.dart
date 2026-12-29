import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

Future<Uint8List?> captureWithCamera(BuildContext context) {
  return Navigator.of(context).push<Uint8List>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const LiveCameraPage(),
    ),
  );
}

class LiveCameraPage extends StatefulWidget {
  const LiveCameraPage({super.key});

  @override
  State<LiveCameraPage> createState() => _LiveCameraPageState();
}

class _LiveCameraPageState extends State<LiveCameraPage> {
  late final String _viewType;
  html.VideoElement? _video;
  html.MediaStream? _stream;
  String? _error;
  bool _ready = false;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    _viewType = 'live-cam-${identityHashCode(this)}-${DateTime.now().microsecondsSinceEpoch}';
    final video = html.VideoElement()
      ..autoplay = true
      ..muted = true
      ..controls = false
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.objectFit = 'cover'
      ..style.backgroundColor = '#000';
    video.setAttribute('playsinline', 'true');
    _video = video;
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) => video);
    _openStream();
  }

  Future<void> _openStream() async {
    final devices = html.window.navigator.mediaDevices;
    if (devices == null) {
      if (mounted) {
        setState(() => _error = 'unavailable');
      }
      return;
    }
    try {
      html.MediaStream stream;
      try {
        stream = await devices.getUserMedia({
          'video': {
            'facingMode': {'ideal': 'environment'},
            'width': {'ideal': 1280},
            'height': {'ideal': 720},
          },
          'audio': false,
        });
      } catch (_) {
        stream = await devices.getUserMedia({'video': true, 'audio': false});
      }
      _stream = stream;
      _video?.srcObject = stream;
      await _video?.play();
      if (mounted) setState(() => _ready = true);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    }
  }

  Future<void> _snap() async {
    final video = _video;
    if (video == null || _capturing) return;
    final w = video.videoWidth;
    final h = video.videoHeight;
    if (w == 0 || h == 0) return;
    setState(() => _capturing = true);
    final canvas = html.CanvasElement(width: w, height: h);
    canvas.context2D.drawImageScaled(video, 0, 0, w, h);
    final dataUrl = canvas.toDataUrl('image/jpeg', 0.85);
    final b64 = dataUrl.split(',').last;
    final bytes = Uint8List.fromList(base64Decode(b64));
    if (mounted) Navigator.of(context).pop(bytes);
  }

  void _stop() {
    _stream?.getTracks().forEach((t) => t.stop());
    _video?.srcObject = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final denied = _error != null;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  const Spacer(),
                  Text(
                    s.capture,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: denied
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              s.cameraPermissionDenied,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          ),
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            HtmlElementView(viewType: _viewType),
                            if (!_ready)
                              const Center(
                                child: CircularProgressIndicator(color: Colors.white),
                              ),
                          ],
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: denied || !_ready ? null : _snap,
                    child: Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.takePhoto,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
