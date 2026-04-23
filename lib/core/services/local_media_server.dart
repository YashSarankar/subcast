import 'dart:io';
import 'dart:convert';

class LocalMediaServer {
  HttpServer? _server;
  String? _localIp;
  final int _port = 8080;

  Future<void> start(String videoPath, String vttContent) async {
    if (_server != null) return;

    // Find local IP address
    _localIp = await _getLocalIp();

    // Bind the server to all interfaces on the chosen port
    _server = await HttpServer.bind(InternetAddress.anyIPv4, _port);
    print('Local server started at http://$_localIp:$_port');

    final videoFile = File(videoPath);

    _server?.listen((HttpRequest request) async {
      // Add CORS headers
      request.response.headers.add('Access-Control-Allow-Origin', '*');
      request.response.headers.add('Access-Control-Allow-Methods', 'GET, OPTIONS');
      request.response.headers.add('Access-Control-Allow-Headers', 'Origin, X-Requested-With, Content-Type, Accept');

      if (request.method == 'OPTIONS') {
        request.response.statusCode = HttpStatus.ok;
        await request.response.close();
        return;
      }

      final path = request.uri.path;

      if (path == '/video.mp4') {
        request.response.headers.contentType = ContentType('video', 'mp4');
        if (await videoFile.exists()) {
          try {
            await request.response.addStream(videoFile.openRead());
          } catch (e) {
            print('Error serving video: $e');
            request.response.statusCode = HttpStatus.internalServerError;
          }
        } else {
          request.response.statusCode = HttpStatus.notFound;
        }
      } else if (path == '/subtitle.vtt') {
        request.response.headers.contentType = ContentType('text', 'vtt');
        request.response.write(vttContent);
      } else {
        request.response.statusCode = HttpStatus.notFound;
      }

      await request.response.close();
    });
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }

  Future<String?> getServerUrl() async {
    if (_localIp == null) _localIp = await _getLocalIp();
    return 'http://$_localIp:$_port';
  }

  Future<String> _getLocalIp() async {
    try {
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        type: InternetAddressType.IPv4,
      );
      if (interfaces.isNotEmpty) {
        return interfaces.first.addresses.first.address;
      }
    } catch (e) {
      print('Error getting local IP: $e');
    }
    return '127.0.0.1';
  }
}
