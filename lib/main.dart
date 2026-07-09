import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set system UI configuration
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  
  // Set orientation lock based on settings
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp, DeviceOrientation.portraitDown, DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chris Tic Tac Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.cyan),
      ),
      home: const ImmersiveWebWrapper(),
    );
  }
}

class ImmersiveWebWrapper extends StatefulWidget {
  const ImmersiveWebWrapper({super.key});

  @override
  State<ImmersiveWebWrapper> createState() => _ImmersiveWebWrapperState();
}

class _ImmersiveWebWrapperState extends State<ImmersiveWebWrapper> {
  late final WebViewController _controller;
  final GlobalKey<RefreshIndicatorState> _refreshKey = GlobalKey<RefreshIndicatorState>();
  bool _isAtTop = true;
  double _dragDistance = 0.0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setOnScrollPositionChange((ScrollPositionChange positionChange) {
        setState(() {
          _isAtTop = positionChange.y == 0;
        });
      })
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            debugPrint('Page finished loading: $url');
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('Web Resource Error: ${error.description}');
          },
        ),
      );

    // Load the hardcoded asset locally
    _controller.loadFlutterAsset('assets/index.html');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        top: false,
        bottom: false,
        left: false,
        right: false,
        child: RefreshIndicator(
          key: _refreshKey,
          onRefresh: () async {
            await _controller.reload();
          },
          child: Listener(
            onPointerDown: (PointerDownEvent event) {
              _dragDistance = 0.0;
              _isDragging = true;
            },
            onPointerMove: (PointerMoveEvent event) {
              if (_isDragging && _isAtTop) {
                _dragDistance += event.delta.dy;
                // If dragged down past threshold (e.g. 140.0 logical pixels)
                if (_dragDistance > 140.0) {
                  _dragDistance = 0.0;
                  _isDragging = false;
                  _refreshKey.currentState?.show();
                }
              }
            },
            onPointerUp: (PointerUpEvent event) {
              _isDragging = false;
              _dragDistance = 0.0;
            },
            onPointerCancel: (PointerCancelEvent event) {
              _isDragging = false;
              _dragDistance = 0.0;
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height,
                child: WebViewWidget(controller: _controller),
              ),
            ),
          ),
        ),
      ),
    );
  }
}