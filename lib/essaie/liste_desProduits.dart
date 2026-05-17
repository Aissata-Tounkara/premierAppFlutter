import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../services/cart_service.dart';
import '../services/cloudinary_service.dart';
import 'cart_page.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'users_page.dart';

class ListeDesProduits extends StatefulWidget {
  final CartService cartService;
  const ListeDesProduits({super.key, required this.cartService});

  @override
  State<ListeDesProduits> createState() => _ListeDesProduitsState();
}

class _ListeDesProduitsState extends State<ListeDesProduits> {
  final ProductService productService = ProductService();
  final ImagePicker picker = ImagePicker();

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60),
        prefixIcon: Icon(icon, color: Colors.white60, size: 20),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE040FB), width: 2),
        ),
      ),
    );
  }

  void _showProductForm({Product? product}) {
    final nameController = TextEditingController(text: product?.name ?? "");
    final priceController = TextEditingController(text: product?.price.toString() ?? "");
    final descriptionController = TextEditingController(text: product?.description ?? "");
    String? imagePath;         // chemin local (File)
    String imageUrl = product?.image ?? "";  // URL Cloudinary existante
    final bool isEdit = product != null;
    bool isUploading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE040FB).withOpacity(0.2),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      // TITRE
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFB0176B), Color(0xFF7C3AED)],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              isEdit ? Icons.edit_outlined : Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            isEdit ? "Modifier produit" : "Ajouter produit",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),
                      Divider(color: Colors.white.withOpacity(0.1)),
                      const SizedBox(height: 16),

                      _buildField(controller: nameController, label: "Nom du produit", icon: Icons.label_outline),
                      const SizedBox(height: 14),
                      _buildField(controller: priceController, label: "Prix (€)", icon: Icons.euro_outlined, keyboard: TextInputType.number),
                      const SizedBox(height: 14),
                      _buildField(controller: descriptionController, label: "Description", icon: Icons.notes_outlined),
                      const SizedBox(height: 20),

                      // IMAGE PICKER
                      GestureDetector(
                        onTap: () async {
                          final XFile? img = await picker.pickImage(source: ImageSource.gallery);
                          if (img != null) {
                            setStateDialog(() => imagePath = img.path);
                          }
                        },
                        child: Container(
                          height: (imagePath != null || imageUrl.isNotEmpty) ? null : 110,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFE040FB).withOpacity(0.4),
                            ),
                          ),
                          clipBehavior: Clip.hardEdge,
                          child: imagePath != null
                              ? Stack(children: [
                                  Image.file(File(imagePath!), width: double.infinity, height: 150, fit: BoxFit.cover),
                                  Positioned.fill(
                                    child: Container(
                                      color: Colors.black.withOpacity(0.35),
                                      child: const Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.edit, color: Colors.white, size: 24),
                                          Text("Changer l'image", style: TextStyle(color: Colors.white, fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ])
                              : imageUrl.isNotEmpty
                                  ? Stack(children: [
                                      Image.network(imageUrl, width: double.infinity, height: 150, fit: BoxFit.cover),
                                      Positioned.fill(
                                        child: Container(
                                          color: Colors.black.withOpacity(0.35),
                                          child: const Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.edit, color: Colors.white, size: 24),
                                              Text("Changer l'image", style: TextStyle(color: Colors.white, fontSize: 12)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ])
                                  : const Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add_photo_alternate_outlined, color: Color(0xFFE040FB), size: 32),
                                        SizedBox(height: 8),
                                        Text("Choisir une image", style: TextStyle(color: Colors.white60, fontSize: 13)),
                                      ],
                                    ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // BOUTONS
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.white.withOpacity(0.3)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: const Text("Annuler", style: TextStyle(color: Colors.white70)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [Color(0xFFB0176B), Color(0xFF7C3AED)]),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ElevatedButton(
                                  onPressed: isUploading ? null : () async {
                                    setStateDialog(() => isUploading = true);

                                    // Upload image si nouvelle image choisie
                                    if (imagePath != null) {
                                      final url = await CloudinaryService.uploadImage(File(imagePath!));
                                      if (url != null) imageUrl = url;
                                    }

                                    final newProduct = Product(
                                      id: product?.id,
                                      name: nameController.text,
                                      price: double.parse(priceController.text),
                                      description: descriptionController.text,
                                      image: imageUrl,
                                    );

                                    if (!isEdit) {
                                      await productService.addProduct(newProduct);
                                    } else {
                                      await productService.updateProduct(newProduct);
                                    }

                                    if (context.mounted) Navigator.pop(context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: isUploading
                                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                      : Text(isEdit ? "Modifier" : "Ajouter", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProductCard(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                height: 160,
                width: double.infinity,
                child: product.image.isNotEmpty
                    ? Image.network(product.image, fit: BoxFit.cover)  // ← Image.network
                    : Container(color: Colors.grey.shade200, child: const Icon(Icons.image_outlined, size: 60, color: Colors.grey)),
              ),
              Positioned(
                top: 10, right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6)],
                  ),
                  child: Text("${product.price} €", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                if (product.description.isNotEmpty)
                  Row(children: [
                    const Icon(Icons.info_outline, size: 13, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(child: Text(product.description, style: const TextStyle(fontSize: 12, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 34,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFFB0176B), Color(0xFF7C3AED)]),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ElevatedButton.icon(
                            onPressed: () {
                              setState(() => widget.cartService.addToCart(product));
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Produit ajouté au panier"), duration: Duration(seconds: 1)));
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, padding: const EdgeInsets.symmetric(horizontal: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                            icon: const Icon(Icons.shopping_cart_outlined, size: 15, color: Colors.white),
                            label: const Text("Panier", style: TextStyle(fontSize: 11, color: Colors.white)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 34,
                      child: OutlinedButton.icon(
                        onPressed: () => _showProductForm(product: product),
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF7C3AED)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 10)),
                        icon: const Icon(Icons.edit_outlined, size: 15, color: Color(0xFF7C3AED)),
                        label: const Text("Modifier", style: TextStyle(fontSize: 11, color: Color(0xFF7C3AED))),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Produits"),
        actions: [
          IconButton(icon: const Icon(Icons.shopping_cart), onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => CartPage(cartService: widget.cartService)));
          }),
          IconButton(icon: const Icon(Icons.add), onPressed: () => _showProductForm()),
          IconButton(icon: const Icon(Icons.people_outline), onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const UsersPage()));
          }),
        ],
      ),
      body: StreamBuilder<List<Product>>(
        stream: productService.getProductsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucun produit"));
          }
          final products = snapshot.data!;
          return Padding(
            padding: const EdgeInsets.all(12),
            child: GridView.builder(
              itemCount: products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.58,
              ),
              itemBuilder: (context, index) => _buildProductCard(products[index]),
            ),
          );
        },
      ),
    );
  }
}