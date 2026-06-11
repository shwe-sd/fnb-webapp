import 'dart:io';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: WebViewScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _webViewController;
  String? _currentUrl;

  @override
  void initState() {
    super.initState();

    // if (Platform.isAndroid) {
    //   WebView.platform = SurfaceAndroidWebView();
    // }

    _initializeWebView();
    _loadSavedUrl();
  }

  void _initializeWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            debugPrint('Page finished loading: $url');
          },
        ),
      );
  }

  Future<void> _loadSavedUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString('user_url');

    if (savedUrl == null || savedUrl.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _promptForUrl());
    } else {
      _currentUrl = savedUrl;
      _webViewController.loadRequest(Uri.parse(savedUrl));
    }
  }

  Future<void> _promptForUrl() async {
    final urlController = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('System Alert'),
        content: TextField(
          controller: urlController,
          decoration: const InputDecoration(hintText: 'Please insert org code.'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(urlController.text.trim()),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final url = result == 'live'
          ? 'https://app-harrys.evolut.com.sg/pos/sglive/Login.html'
          : (result.startsWith('http') ? result : 'https://$result');

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_url', url);

      setState(() {
        _currentUrl = url;
      });

      _webViewController.loadRequest(Uri.parse(url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _webViewController),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.settings, color: Colors.black, size: 30),
                onPressed: _promptForUrl,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
