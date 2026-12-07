import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileRepository {
  ProfileRepository(this._database);
  final FirebaseFirestore _database;

  DocumentReference<Map<String, dynamic>> _profile(String uid) =>
      _database.collection('profiles').doc(uid);

  Future<({String name, String city, String phone})> load(String uid) async {
    final data = (await _profile(uid).get()).data();
    return (
      name: data?['name'] as String? ?? '',
      city: data?['city'] as String? ?? '',
      phone: data?['phone'] as String? ?? '',
    );
  }

  Future<void> save(String uid, String name, String city, String phone) =>
      _profile(uid).set({'name': name, 'city': city, 'phone': phone});
}
