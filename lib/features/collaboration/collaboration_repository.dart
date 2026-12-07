import 'package:cloud_firestore/cloud_firestore.dart';

import '../cases/help_case.dart';

enum OfferStatus {
  interested('Interés'),
  offered('Ofrecimiento pendiente'),
  accepted('Aceptado'),
  rejected('Rechazado'),
  confirmed('Confirmado');

  const OfferStatus(this.label);
  final String label;
}

class CollaborationRepository {
  CollaborationRepository(this.db);
  final FirebaseFirestore db;

  CollectionReference<Map<String, dynamic>> get offers =>
      db.collection('offers');

  DocumentReference<Map<String, dynamic>> offer(String id) => offers.doc(id);

  String idFor(String caseId, String helper) => '${caseId}_$helper';

  Stream<QuerySnapshot<Map<String, dynamic>>> forUser(String uid) =>
      offers.where('participants', arrayContains: uid).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> inbox(String uid) => db
      .collection('inbox')
      .doc(uid)
      .collection('events')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots();

  Future<void> markRead(String uid, String eventId) =>
      _events(uid)
          .doc(eventId)
          .update({'readAt': FieldValue.serverTimestamp()});

  Future<void> start(HelpCase item, String helper, OfferStatus status) async {
    final ref = offer(idFor(item.id, helper));
    final event = _events(item.ownerId).doc();
    await db.runTransaction((tx) async {
      final existing = await tx.get(ref);
      if (existing.exists &&
          (status != OfferStatus.offered ||
              existing.data()?['status'] != OfferStatus.interested.name)) {
        return;
      }

      final change = {
        'status': status.name,
        'eventKind': status.name,
        'eventId': event.id,
        'eventBy': helper,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (existing.exists) {
        tx.update(ref, change);
      } else {
        tx.set(ref, {
          ...change,
          'caseId': item.id,
          'caseTitle': item.title,
          'ownerId': item.ownerId,
          'helperId': helper,
          'participants': [item.ownerId, helper],
        });
      }
      tx.set(event, _event(ref.id, status.name));
    });
  }

  Future<void> change(
    DocumentSnapshot<Map<String, dynamic>> previous,
    String actor,
    OfferStatus next,
  ) async {
    final old = previous.data()!;
    final recipient = actor == old['ownerId']
        ? old['helperId'] as String
        : old['ownerId'] as String;
    final event = _events(recipient).doc();
    await db.runTransaction((tx) async {
      final current = await tx.get(previous.reference);
      if (current.data()?['status'] != old['status']) {
        throw StateError('El ofrecimiento cambió.');
      }
      tx.update(previous.reference, {
        'status': next.name,
        'eventKind': next.name,
        'eventId': event.id,
        'eventBy': actor,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.set(event, _event(previous.id, next.name));
    });
  }

  Future<void> send(
    DocumentSnapshot<Map<String, dynamic>> conversation,
    String actor,
    String message,
  ) async {
    final data = conversation.data()!;
    final recipient = actor == data['ownerId']
        ? data['helperId'] as String
        : data['ownerId'] as String;
    final event = _events(recipient).doc();
    final batch = db.batch();
    batch.update(conversation.reference, {
      'eventKind': 'message',
      'eventId': event.id,
      'eventBy': actor,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(conversation.reference.collection('messages').doc(event.id), {
      'senderId': actor,
      'text': message,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(event, _event(conversation.id, 'message'));
    await batch.commit();
  }

  CollectionReference<Map<String, dynamic>> _events(String uid) =>
      db.collection('inbox').doc(uid).collection('events');

  Map<String, Object> _event(String offerId, String kind) => {
    'offerId': offerId,
    'kind': kind,
    'createdAt': FieldValue.serverTimestamp(),
  };
}
