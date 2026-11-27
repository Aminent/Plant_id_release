import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'firebase_storage_helper.dart';

class PlantSearch {
  final String id;
  final String dateTime;
  final String plantName;
  final bool isHealthy;
  final String imageUrl; 
  final String? symptoms;
  final String? precautions;
  final String? solutions;
  final String? region;

  PlantSearch({
    required this.id,
    required this.dateTime,
    required this.plantName,
    required this.isHealthy,
    required this.imageUrl, 
    this.symptoms,
    this.precautions,
    this.solutions,
    this.region,
  });
  Map<String, dynamic> toMap() {
    return {
      'dateTime': dateTime,
      'plantName': plantName,
      'isHealthy': isHealthy,
      'imageUrl': imageUrl, 
      'symptoms': symptoms,
      'precautions': precautions,
      'solutions': solutions,
      'region': region,
    };
  }

  factory PlantSearch.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PlantSearch(
      id: doc.id,
      dateTime: data['dateTime'] ?? '',
      plantName: data['plantName'] ?? '',
      isHealthy: data['isHealthy'] ?? false,
      imageUrl: data['imageUrl'] ?? '', 
      symptoms: data['symptoms'],
      precautions: data['precautions'],
      solutions: data['solutions'],
      region: data['region'],
    );
  }
}

class FirebaseHelper {
  static CollectionReference<Map<String, dynamic>> _getUserCollection() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }
    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('plant_history');
  }

  static Future<void> insertSearch(PlantSearch search) async {
    final collection = _getUserCollection();
    await collection.add(search.toMap());
  }

  static Future<List<PlantSearch>> getAllSearches() async {
    final collection = _getUserCollection();
    final querySnapshot =
    await collection.orderBy('dateTime', descending: true).get();
    return querySnapshot.docs
        .map((doc) => PlantSearch.fromDocument(doc))
        .toList();
  }

  static Future<void> deleteAllSearches() async {
    final searches = await getAllSearches();
    for (var search in searches) {
      try {
        await FirebaseStorageHelper.deleteImageByUrl(search.imageUrl);
      } catch (_) {}
    }
    final collection = _getUserCollection();
    final snapshot = await collection.get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  Future<String> getRegion() async {
    try {
      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      final placemarks = await placemarkFromCoordinates(
          position.latitude, position.longitude);
      return placemarks.first.administrativeArea ?? "Inconnue";
    } catch (_) {
      return "Inconnue";
    }
  }
}