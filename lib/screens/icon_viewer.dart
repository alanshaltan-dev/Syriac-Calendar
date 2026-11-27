import 'package:flutter/material.dart';

/// Shows a full-screen, zoomable icon.
void showIcon(BuildContext context, String asset, String title) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: Text(title, style: const TextStyle(fontSize: 16))),
      body: Center(
        child: InteractiveViewer(maxScale: 4, child: Image.asset(asset)),
      ),
    ),
  ));
}
