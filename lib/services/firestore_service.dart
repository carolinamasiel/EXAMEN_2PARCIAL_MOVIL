import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/brand.dart';
import '../models/car_model.dart';
import '../models/vehicle.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // BRANDS
  Stream<List<Brand>> getBrands() {
    return _db.collection('brands').snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => Brand.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  Future<void> addBrand(Brand brand) async {
    await _db.collection('brands').doc(brand.code).set(brand.toMap());
  }

  Future<void> updateBrand(Brand brand) async {
    await _db.collection('brands').doc(brand.id).update(brand.toMap());
  }

  Future<void> deleteBrand(String id) async {
    await _db.collection('brands').doc(id).delete();
  }

  // MODELS
  Stream<List<CarModel>> getModels() {
    return _db.collection('models').snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => CarModel.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  Future<void> addModel(CarModel model) async {
    await _db.collection('models').doc(model.code).set(model.toMap());
  }

  Future<void> updateModel(CarModel model) async {
    await _db.collection('models').doc(model.id).update(model.toMap());
  }

  Future<void> deleteModel(String id) async {
    await _db.collection('models').doc(id).delete();
  }

  // VEHICLES
  Stream<List<Vehicle>> getVehicles() {
    return _db.collection('vehicles').snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => Vehicle.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  Future<void> addVehicle(Vehicle vehicle) async {
    await _db.collection('vehicles').doc(vehicle.code).set(vehicle.toMap());
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    await _db.collection('vehicles').doc(vehicle.id).update(vehicle.toMap());
  }

  Future<void> deleteVehicle(String id) async {
    await _db.collection('vehicles').doc(id).delete();
  }
}