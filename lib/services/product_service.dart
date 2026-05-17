import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'products';

  Stream<List<Product>> getProductsStream() {
    return _firestore.collection(_collection).snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => Product.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  Future<void> addProduct(Product product) async {
    await _firestore.collection(_collection).add(product.toMap());
  }

  Future<void> updateProduct(Product product) async {
    await _firestore.collection(_collection).doc(product.id).update(product.toMap());
  }

  Future<void> removeProduct(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}