import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'image_viewer/view/image_viewer_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aurora Image Viewer',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const ImageViewerPage(),
    );
  }
}
