// lib/models/Product.dart - Version corrigée
class Product {
  String id;
  String name;
  String description;
  String price;
  String categorie;
  int stock;
  String? image;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.categorie,
    required this.stock,
    this.image,
  });

  // Constructeur depuis JSON pour l'API avec gestion d'erreur améliorée
  factory Product.fromJson(Map<String, dynamic> json) {
    try {
      // Extraction sécurisée de l'image
      String? imageUrl;
      if (json['images'] != null) {
        if (json['images'] is List && (json['images'] as List).isNotEmpty) {
          var firstImage = (json['images'] as List)[0];
          if (firstImage is String) {
            imageUrl = firstImage;
          } else if (firstImage is Map<String, dynamic> && firstImage['url'] != null) {
            imageUrl = firstImage['url'].toString();
          }
        }
      } else if (json['image'] != null && json['image'] is String) {
        imageUrl = json['image'];
      }

      return Product(
        id: _extractString(json, ['_id', 'id']) ?? '',
        name: _extractString(json, ['nom', 'name']) ?? '',
        description: _extractString(json, ['description']) ?? '',
        price: _extractString(json, ['prix', 'price']) ?? '0',
        categorie: _extractString(json, ['categorie', 'category']) ?? '',
        stock: _extractInt(json, ['stock']) ?? 0,
        image: imageUrl,
      );
    } catch (e) {
      print('Erreur lors de la désérialisation du produit: $e');
      print('JSON reçu: $json');
      
      // Retourner un produit par défaut en cas d'erreur
      return Product(
        id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
        name: json['nom']?.toString() ?? json['name']?.toString() ?? 'Produit inconnu',
        description: json['description']?.toString() ?? '',
        price: json['prix']?.toString() ?? json['price']?.toString() ?? '0',
        categorie: json['categorie']?.toString() ?? json['category']?.toString() ?? '',
        stock: 0,
        image: null,
      );
    }
  }

  // Méthode utilitaire pour extraire une chaîne de caractères
  static String? _extractString(Map<String, dynamic> json, List<String> keys) {
    for (String key in keys) {
      if (json[key] != null) {
        return json[key].toString();
      }
    }
    return null;
  }

  // Méthode utilitaire pour extraire un entier
  static int? _extractInt(Map<String, dynamic> json, List<String> keys) {
    for (String key in keys) {
      if (json[key] != null) {
        if (json[key] is int) {
          return json[key];
        } else if (json[key] is String) {
          return int.tryParse(json[key]);
        } else {
          return int.tryParse(json[key].toString());
        }
      }
    }
    return null;
  }

  // Convertir en JSON pour l'API
  Map<String, dynamic> toJson() {
    return {
      'nom': name,
      'description': description,
      'prix': price,
      'categorie': categorie,
      'stock': stock.toString(),
    };
  }

  // Constructeur de copie pour les modifications
  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? price,
    String? categorie,
    int? stock,
    String? image,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      categorie: categorie ?? this.categorie,
      stock: stock ?? this.stock,
      image: image ?? this.image,
    );
  }

  @override
  String toString() {
    return 'Product{id: $id, name: $name, price: $price, stock: $stock, categorie: $categorie}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}