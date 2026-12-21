import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

void main() {
  runApp(const DrilloraApp());
}

class DrilloraApp extends StatelessWidget {
  const DrilloraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Drillora',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      home: const Scaffold(
        appBar: AppBar(title: Text('Drillora')),
        body: Center(
          child: Text(
            'Emergency and rescue drills',
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}
