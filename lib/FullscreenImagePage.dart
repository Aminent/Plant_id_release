import 'dart:io';

import 'package:flutter/material.dart';

class FullscreenImagePage extends StatelessWidget {
  final File? imageFile;
  final String? networkUrl;

  const FullscreenImagePage({Key? key, this.imageFile, this.networkUrl})
      : assert(imageFile != null || networkUrl != null),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.pop(context),
        child: Center(
          child: InteractiveViewer(
            panEnabled: true,
            scaleEnabled: true,
            minScale: 0.5,
            maxScale: 5,
            child: imageFile != null
                ? Image.file(imageFile!, fit: BoxFit.contain)
                : Image.network(networkUrl!, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
