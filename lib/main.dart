import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ujian Online',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const WebPage(),
    );
  }
}

class WebPage extends StatefulWidget {
  const WebPage({super.key});

  @override
  State<WebPage> createState() => _WebPageState();
}

class _WebPageState extends State<WebPage> with WidgetsBindingObserver {
  late final WebViewController controller;
  static const platform = MethodChannel('com.example.app/lock');
  bool _isLocked = false;
  bool _hasAttemptedLock = false;
  Timer? _lockCheckTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Delay activation to ensure activity is in foreground
    Future.delayed(const Duration(seconds: 1), () async {
      await _startLockTask();
      _hasAttemptedLock = true;
      _startMonitoringLock();
    });

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse('https://saccharofarinaceous-aciculate-laurence.ngrok-free.dev/login'));
  }

  Future<void> _startLockTask() async {
    try {
      debugPrint("Attempting to start lock task...");
      await platform.invokeMethod('startLockTask');
    } on PlatformException catch (e) {
      debugPrint("Failed to start lock task: '${e.message}'.");
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lockCheckTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Jika aplikasi kembali fokus (sesudah pop-up sistem hilang)
    if (state == AppLifecycleState.resumed) {
      _checkLockAndExit();
    }
    // Jika aplikasi masuk ke background (siswa mencoba lari)
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _checkLockAndExit();
    }
  }

  Future<void> _checkLockAndExit() async {
    try {
      final bool locked = await platform.invokeMethod('isTargetLocked');
      debugPrint("Lifecycle check: locked = $locked");
      if (!locked && _hasAttemptedLock) {
        // Jika tidak terkunci saat sudah dicoba, tutup paksa lewat native!
        debugPrint("Validation Failed on Lifecycle: Closing App");
        await platform.invokeMethod('closeApp');
      }
    } catch (e) {
      debugPrint("Error in lifecycle check: $e");
    }
  }

  void _startMonitoringLock() {
    _lockCheckTimer?.cancel();
    _lockCheckTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      try {
        final bool locked = await platform.invokeMethod('isTargetLocked');
        debugPrint("Monitoring Lock: locked = $locked");

        if (locked) {
          debugPrint("Siswa menekan Got It!");
          if (mounted) {
            setState(() {
              _isLocked = true;
            });
          }
          timer.cancel();
        } else {
          // Cek jika sudah lebih dari 15 detik belum dikunci
          if (timer.tick > 7) {
            // 7 * 2 detik = 14 detik
            debugPrint("Batas waktu habis: Menampilkan overlay");
            timer.cancel();
            if (mounted) {
              _showBlockedOverlay();
            }
          }
        }
      } catch (e) {
        debugPrint("Error in monitoring: $e");
      }
    });
  }

  void _showBlockedOverlay() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: Colors.black, // Layar Hitam
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 80),
                const SizedBox(height: 20),
                const Text(
                  "AKSES DITOLAK",
                  style: TextStyle(
                      color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text(
                    "Anda harus memilih 'GOT IT' untuk mengikuti ujian. Aplikasi akan ditutup.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // Tutup paksa lewat native
                    await platform.invokeMethod('closeApp');
                  },
                  child: const Text("KELUAR SEKARANG"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _stopLockTask() async {
    try {
      await platform.invokeMethod('stopLockTask');
    } on PlatformException catch (e) {
      debugPrint("Failed to stop lock task: '${e.message}'.");
    }
  }

  Future<void> _showExitConfirmation(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi'),
          content: const Text('Apakah Anda yakin ingin keluar?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Ya'),
              onPressed: () async {
                await _stopLockTask();
                SystemNavigator.pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        // Do nothing on back button
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ujian Online'),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(50.0),
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      controller.reload();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('RELOAD'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      debugPrint("Test Exit triggered");
                      await platform.invokeMethod('closeApp');
                    },
                    icon: const Icon(Icons.warning),
                    label: const Text('DIAGNOSE'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showExitConfirmation(context),
                    icon: const Icon(Icons.exit_to_app),
                    label: const Text('KELUAR'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: WebViewWidget(controller: controller),
      ),
    );
  }
}
