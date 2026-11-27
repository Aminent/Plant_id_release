import 'dart:io';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';

/// Shows image preview dialog with confirm/retry buttons
Future<void> showImagePreviewDialog(
  BuildContext context,
  File image,
  VoidCallback onConfirm,
  VoidCallback onRetry,
) {
  return showDialog(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 400,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                child: PhotoView(
                  imageProvider: FileImage(image),
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 2,
                  backgroundDecoration: BoxDecoration(color: Colors.white),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    icon: Icon(Icons.refresh),
                    label: Text('Reprendre'),
                    onPressed: () {
                      Navigator.pop(context);
                      onRetry();
                    },
                  ),
                  ElevatedButton.icon(
                    icon: Icon(Icons.check),
                    label: Text('Confirmer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
