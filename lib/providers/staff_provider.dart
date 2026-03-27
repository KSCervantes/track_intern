import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class StaffProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<StaffModel> _staff = [];
  bool _isLoading = false;

  List<StaffModel> get staff => _staff;
  bool get isLoading => _isLoading;

  List<String> get departments {
    final depts = _staff.map((s) => s.department).toSet().toList();
    depts.sort();
    return depts;
  }

  Future<void> loadStaff() async {
    _isLoading = true;
    notifyListeners();

    try {
      QuerySnapshot snapshot = await _firestore
          .collection('staff')
          .orderBy('name')
          .get();

      _staff = snapshot.docs
          .map((doc) => StaffModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error loading staff: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addStaff(StaffModel staff) async {
    try {
      await _firestore.collection('staff').add(staff.toMap());
      await loadStaff();
    } catch (e) {
      print('Error adding staff: $e');
    }
  }

  Future<void> updateStaff(String staffId, StaffModel staff) async {
    try {
      await _firestore.collection('staff').doc(staffId).update(staff.toMap());
      await loadStaff();
    } catch (e) {
      print('Error updating staff: $e');
    }
  }

  Future<void> deleteStaff(String staffId) async {
    try {
      await _firestore.collection('staff').doc(staffId).delete();
      _staff.removeWhere((staff) => staff.id == staffId);
      notifyListeners();
    } catch (e) {
      print('Error deleting staff: $e');
    }
  }
}

