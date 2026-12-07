import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

import 'help_case.dart';

class CaseRepository {
  CaseRepository(this.database);
  final FirebaseFirestore database;

  CollectionReference<Map<String, dynamic>> get cases =>
      database.collection('cases');

  Stream<List<HelpCase>> watchCases() => cases
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(HelpCase.fromDocument).toList());

  Stream<List<HelpCase>> watchOwnedCases(String ownerId) => cases
      .where('ownerId', isEqualTo: ownerId)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(HelpCase.fromDocument).toList());

  Stream<HelpCase?> watchCase(String id) => cases
      .doc(id)
      .snapshots()
      .map((doc) => doc.exists ? HelpCase.fromDocument(doc) : null);

  Future<void> save({
    String? id,
    required String ownerId,
    required String title,
    required String description,
    required String city,
    required String category,
    required LatLng location,
    required String photoUrl,
    required String contactPhone,
  }) {
    final point = approximateLocation(location);
    final fields = <String, Object?>{
      'title': title,
      'description': description,
      'city': city,
      'category': category,
      'location': GeoPoint(point.latitude, point.longitude),
      'photoUrl': photoUrl,
      if (contactPhone.isNotEmpty) 'contactPhone': contactPhone,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (id != null) {
      return cases.doc(id).update({
        ...fields,
        'photoId': FieldValue.delete(),
        if (contactPhone.isEmpty) 'contactPhone': FieldValue.delete(),
      });
    }
    return cases.doc().set({
      ...fields,
      'ownerId': ownerId,
      'status': CaseStatus.open.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String id) => cases.doc(id).delete();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchHistory(String id) => cases
      .doc(id)
      .collection('history')
      .orderBy('createdAt', descending: true)
      .snapshots();

  Future<void> changeStatus(HelpCase item, CaseStatus next) {
    final caseRef = cases.doc(item.id);
    final history = caseRef.collection('history').doc();
    return database.runTransaction((transaction) async {
      final current = await transaction.get(caseRef);
      if (current.data()?['status'] != item.status.name ||
          next == item.status) {
        throw StateError('El estado ya cambió.');
      }
      transaction.update(caseRef, {
        'status': next.name,
        'lastHistoryId': history.id,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(history, {
        'from': item.status.name,
        'to': next.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
