import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: WebViewApp(),
  ));
}

class WebViewApp extends StatefulWidget {
  const WebViewApp({super.key});

  @override
  State<WebViewApp> createState() => _WebViewAppState();
}

class _WebViewAppState extends State<WebViewApp> {
  late final WebViewController controller;
  final String targetUrl = 'https://bowlmates.club/user/UI/index-tw-pwa2.html?page=twHome';

  // Имя канала связи. В JS это будет window.BowlmatesApp
  final String jsChannelName = 'BowlmatesApp';

  @override
  void initState() {
    super.initState();
    
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      // 1. Добавляем канал связи JS -> Flutter
      ..addJavaScriptChannel(
        jsChannelName,
        onMessageReceived: (JavaScriptMessage message) {
          // Этот код сработает, когда сайт выполнит window.BowlmatesApp.postMessage(...)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Получено из JS: ${message.message}'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            // 2. ИНЪЕКЦИЯ ДЛЯ ТЕСТА:
            // Добавляем кнопку прямо на сайт, чтобы проверить работу канала без правки кода сайта
            controller.runJavaScript('''
              if (!document.getElementById('flutter-test-btn')) {
                const btn = document.createElement("button");
                btn.id = "flutter-test-btn";
                btn.innerHTML = "TEST TO FLUTTER";
                btn.style.cssText = "position:fixed; bottom:50px; right:20px; z-index:99999; background:red; color:white; padding:15px; border:none; border-radius:50px; font-weight:bold; box-shadow:0 4px 10px rgba(0,0,0,0.3);";
                
                btn.onclick = function() {
                  // ВОТ ГЛАВНАЯ СТРОКА: Отправка данных во Flutter
                  if (window.$jsChannelName) {
                    window.$jsChannelName.postMessage("Button clicked at " + new Date().toLocaleTimeString());
                  } else {
                    alert("Приложение не обнаружено");
                  }
                };
                
                document.body.appendChild(btn);
              }
            ''');
          },
        ),
      )
      ..loadRequest(Uri.parse(targetUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: WebViewWidget(controller: controller),
      ),
      // Пример обратной связи Flutter -> JS (нативная кнопка)
      floatingActionButton: FloatingActionButton(
        mini: true,
        child: const Icon(Icons.refresh),
        onPressed: () {
          controller.reload();
        },
      ),
    );
  }
}
