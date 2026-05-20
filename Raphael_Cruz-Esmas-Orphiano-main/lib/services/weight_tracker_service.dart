import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/weight_entry_model.dart';

class WeightTrackerService {
  WeightTrackerService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  static const int maxStoredEntries = 7;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>>? get _entriesRef {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    return _firestore.collection('users').doc(uid).collection('weight_entries');
  }

  Future<List<WeightEntryModel>> loadEntries() async {
    final entriesRef = _entriesRef;
    if (entriesRef == null) return [];

    final snapshot = await entriesRef.orderBy('date').get();
    return snapshot.docs.map(WeightEntryModel.fromDocument).toList();
  }

  Future<void> saveEntry({
    required double weight,
    required double heightCentimeters,
  }) async {
    final entriesRef = _entriesRef;
    if (entriesRef == null) return;

    final heightMeters = heightCentimeters / 100;
    final bmi = weight / (heightMeters * heightMeters);

    await entriesRef.add({
      'weight': weight,
      'bmi': bmi,
      'date': Timestamp.now(),
    });

    await _deleteExcessEntries(entriesRef);
  }

  Future<void> _deleteExcessEntries(
    CollectionReference<Map<String, dynamic>> entriesRef,
  ) async {
    final snapshot = await entriesRef.orderBy('date').get();
    final excessCount = snapshot.docs.length - maxStoredEntries;
    if (excessCount <= 0) return;

    for (var i = 0; i < excessCount; i++) {
      await snapshot.docs[i].reference.delete();
    }
  }
}
