import '../models/product.dart';

class CartService {

  List<Product> cart = [];

  void addToCart(Product product) {
    cart.add(product);
  }

  void removeFromCart(int index) {
    cart.removeAt(index);
  }

  List<Product> getCart() {
    return cart;
  }

  double total() {
    double sum = 0;
    for (var p in cart) {
      sum += p.price;
    }
    return sum;
  }
}