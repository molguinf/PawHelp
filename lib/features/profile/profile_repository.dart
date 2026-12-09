import 'package:cloud_firestore/cloud_firestore.dart';

typedef Profile = ({String name, String city, String phone});

class ProfileRepository {
  ProfileRepository(this._database);
  final FirebaseFirestore _database;

  DocumentReference<Map<String, dynamic>> _profile(String uid) =>
      _database.collection('profiles').doc(uid);

  static Profile _fromData(Map<String, dynamic>? data) => (
    name: data?['name'] as String? ?? '',
    city: data?['city'] as String? ?? '',
    phone: data?['phone'] as String? ?? '',
  );

  Future<Profile> load(String uid) async =>
      _fromData((await _profile(uid).get()).data());

  Stream<Profile> watch(String uid) =>
      _profile(uid).snapshots().map((doc) => _fromData(doc.data()));

  Future<void> save(String uid, String name, String city, String phone) =>
      _profile(uid).set({'name': name, 'city': city, 'phone': phone});
}
