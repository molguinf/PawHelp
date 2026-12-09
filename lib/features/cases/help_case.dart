import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

/// Descripción corta de cada tipo de ayuda.
const helpCategoryDetails = {
  'Alimento': 'Comida y agua para animales en la calle o en hogares de paso.',
  'Hogar temporal': 'Un espacio seguro mientras el animal encuentra familia.',
  'Atención veterinaria': 'Consultas, curaciones, vacunas o esterilización.',
  'Adopción': 'Animales listos para un hogar definitivo.',
  'Voluntariado': 'Traslados, paseos, difusión o tiempo para ayudar.',
};

/// Foto de referencia de cada tipo de ayuda.
const helpCategoryImages = {
  'Alimento': 'assets/images/help-food.jpg',
  'Hogar temporal': 'assets/images/help-foster.jpg',
  'Atención veterinaria': 'assets/images/help-vet.jpg',
  'Adopción': 'assets/images/help-adoption.jpg',
  'Voluntariado': 'assets/images/help-volunteer.jpg',
};

const helpCategories = [
  'Alimento',
  'Hogar temporal',
  'Atención veterinaria',
  'Adopción',
  'Voluntariado',
];

const bolivianCities = <String, LatLng>{
  'La Paz': LatLng(-16.5000, -68.1500),
  'El Alto': LatLng(-16.5100, -68.1900),
  'Cochabamba': LatLng(-17.3900, -66.1600),
  'Santa Cruz de la Sierra': LatLng(-17.7800, -63.1800),
  'Sucre': LatLng(-19.0400, -65.2600),
  'Oruro': LatLng(-17.9700, -67.1100),
  'Potosí': LatLng(-19.5900, -65.7500),
  'Tarija': LatLng(-21.5300, -64.7300),
  'Trinidad': LatLng(-14.8300, -64.9000),
  'Cobija': LatLng(-11.0300, -68.7700),
};

enum CaseStatus {
  open('Abierto'),
  coordinating('Coordinando ayuda'),
  resolved('Resuelto');

  const CaseStatus(this.label);
  final String label;
}

class HelpCase {
  const HelpCase({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.city,
    required this.category,
    required this.location,
    required this.status,
    required this.photoUrl,
    this.contactPhone = '',
    this.createdAt,
  });

  factory HelpCase.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;
    final point = data['location'] as GeoPoint;
    return HelpCase(
      id: document.id,
      ownerId: data['ownerId'] as String,
      title: data['title'] as String,
      description: data['description'] as String,
      city: data['city'] as String,
      category: data['category'] as String,
      location: LatLng(point.latitude, point.longitude),
      status: CaseStatus.values.byName(data['status'] as String),
      photoUrl: data['photoUrl'] as String,
      contactPhone: data['contactPhone'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  final String id,
      ownerId,
      title,
      description,
      city,
      category,
      photoUrl,
      contactPhone;
  final LatLng location;
  final CaseStatus status;
  final DateTime? createdAt;
}

LatLng approximateLocation(LatLng point) => LatLng(
  (point.latitude * 100).round() / 100,
  (point.longitude * 100).round() / 100,
);
