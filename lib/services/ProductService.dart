// lib/services/ProductService.dart - Version corrigée pour l'upload d'images
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:gestion_produit/services/LoginService.dart';
import 'package:gestion_produit/models/Product.dart';
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';

class ProductService {
  static const String baseUrl = 'https://api-exam-flutter-l3.smartek.sn/api';

  // Headers avec authentification
  static Future<Map<String, String>> _getAuthHeaders() async {
    final token = await LoginService.getToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  // Headers pour multipart/form-data
  static Future<Map<String, String>> _getAuthHeadersMultipart() async {
    final token = await LoginService.getToken();
    return {
      'Authorization': 'Bearer $token',
    };
  }

  // Vérifier si le fichier est une image valide
  static bool _isValidImageFile(File file) {
    final mimeType = lookupMimeType(file.path);
    if (mimeType == null) return false;
    
    final validTypes = [
      'image/jpeg',
      'image/jpg', 
      'image/png',
      'image/gif',
      'image/webp'
    ];
    
    return validTypes.contains(mimeType.toLowerCase());
  }

  // Obtenir le MediaType pour l'image
  static MediaType? _getImageMediaType(File file) {
    final mimeType = lookupMimeType(file.path);
    if (mimeType == null) return null;
    
    final parts = mimeType.split('/');
    if (parts.length == 2) {
      return MediaType(parts[0], parts[1]);
    }
    return null;
  }

  // Lister tous les produits avec gestion d'erreur améliorée
  static Future<List<Product>> getAllProducts() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/products'),
        headers: headers,
      );

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Parsed Data: $data');
        
        if (data['success'] == true && data['data'] is List) {
          List<dynamic> productsJson = data['data'];
          print('Products JSON: $productsJson');
          
          List<Product> products = [];
          for (var json in productsJson) {
            try {
              products.add(Product.fromJson(json));
            } catch (e) {
              print('Erreur lors de la création du produit: $e');
              print('JSON problématique: $json');
            }
          }
          return products;
        } else if (data['data'] is List) {
          List<dynamic> productsJson = data['data'];
          List<Product> products = [];
          for (var json in productsJson) {
            try {
              products.add(Product.fromJson(json));
            } catch (e) {
              print('Erreur lors de la création du produit: $e');
              print('JSON problématique: $json');
            }
          }
          return products;
        }
        return [];
      } else {
        print('Erreur HTTP: ${response.statusCode} - ${response.body}');
        throw Exception('Erreur lors du chargement des produits: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception dans getAllProducts: $e');
      throw Exception('Erreur de réseau: ${e.toString()}');
    }
  }

  // Créer un nouveau produit avec validation d'image améliorée
  static Future<Map<String, dynamic>> createProduct({
    required String nom,
    required String description,
    required String prix,
    required String categorie,
    required String stock,
    File? image,
  }) async {
    try {
      // Validation de l'image avant envoi
      if (image != null) {
        if (!await image.exists()) {
          return {
            'success': false,
            'message': 'Le fichier image n\'existe pas',
          };
        }

        if (!_isValidImageFile(image)) {
          return {
            'success': false,
            'message': 'Format d\'image non supporté. Utilisez JPEG, PNG, GIF ou WebP',
          };
        }

        // Vérifier la taille du fichier (max 5MB)
        final fileSize = await image.length();
        if (fileSize > 5 * 1024 * 1024) {
          return {
            'success': false,
            'message': 'L\'image est trop volumineuse (max 5MB)',
          };
        }

        print('Image validée: ${image.path}, taille: ${fileSize} bytes');
      }

      final headers = await _getAuthHeadersMultipart();
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/products'),
      );
      
      // Ajouter les headers
      request.headers.addAll(headers);
      
      // Ajouter les champs texte
      request.fields['nom'] = nom;
      request.fields['description'] = description;
      request.fields['prix'] = prix;
      request.fields['categorie'] = categorie;
      request.fields['stock'] = stock;
      
      print('Champs envoyés: ${request.fields}');
      
      // Ajouter l'image si elle existe avec le bon nom de champ et MediaType
      if (image != null) {
        final mediaType = _getImageMediaType(image);
        if (mediaType != null) {
          var multipartFile = await http.MultipartFile.fromPath(
            'images', // Nom du champ attendu par l'API
            image.path,
            contentType: mediaType,
          );
          request.files.add(multipartFile);
          print('Image ajoutée: ${image.path}, type: $mediaType');
        } else {
          return {
            'success': false,
            'message': 'Impossible de déterminer le type de l\'image',
          };
        }
      }

      print('Envoi de la requête...');
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Create Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'Produit créé avec succès',
          'product': data['data'] != null ? Product.fromJson(data['data']) : null,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Erreur lors de la création du produit',
        };
      }
    } catch (e) {
      print('Exception dans createProduct: $e');
      return {
        'success': false,
        'message': 'Erreur de réseau: ${e.toString()}',
      };
    }
  }

  // Modifier un produit avec validation d'image améliorée
  static Future<Map<String, dynamic>> updateProduct({
    required String id,
    required String nom,
    required String description,
    required String prix,
    required String categorie,
    required String stock,
    File? image,
  }) async {
    try {
      // Validation de l'image avant envoi
      if (image != null) {
        if (!await image.exists()) {
          return {
            'success': false,
            'message': 'Le fichier image n\'existe pas',
          };
        }

        if (!_isValidImageFile(image)) {
          return {
            'success': false,
            'message': 'Format d\'image non supporté. Utilisez JPEG, PNG, GIF ou WebP',
          };
        }

        // Vérifier la taille du fichier (max 5MB)
        final fileSize = await image.length();
        if (fileSize > 5 * 1024 * 1024) {
          return {
            'success': false,
            'message': 'L\'image est trop volumineuse (max 5MB)',
          };
        }

        print('Image validée: ${image.path}, taille: ${fileSize} bytes');
      }

      final headers = await _getAuthHeadersMultipart();
      
      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/products/$id'),
      );
      
      // Ajouter les headers
      request.headers.addAll(headers);
      
      // Ajouter les champs texte
      request.fields['nom'] = nom;
      request.fields['description'] = description;
      request.fields['prix'] = prix;
      request.fields['categorie'] = categorie;
      request.fields['stock'] = stock;
      
      // Ajouter l'image si elle existe avec le bon MediaType
      if (image != null) {
        final mediaType = _getImageMediaType(image);
        if (mediaType != null) {
          var multipartFile = await http.MultipartFile.fromPath(
            'images',
            image.path,
            contentType: mediaType,
          );
          request.files.add(multipartFile);
          print('Image ajoutée pour update: ${image.path}, type: $mediaType');
        } else {
          return {
            'success': false,
            'message': 'Impossible de déterminer le type de l\'image',
          };
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Update Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'Produit modifié avec succès',
          'product': data['data'] != null ? Product.fromJson(data['data']) : null,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Erreur lors de la modification du produit',
        };
      }
    } catch (e) {
      print('Exception dans updateProduct: $e');
      return {
        'success': false,
        'message': 'Erreur de réseau: ${e.toString()}',
      };
    }
  }

  // Supprimer un produit
  static Future<Map<String, dynamic>> deleteProduct(String id) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/products/$id'),
        headers: headers,
      );

      print('Delete Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        return {
          'success': true,
          'message': 'Produit supprimé avec succès',
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Erreur lors de la suppression du produit',
        };
      }
    } catch (e) {
      print('Exception dans deleteProduct: $e');
      return {
        'success': false,
        'message': 'Erreur de réseau: ${e.toString()}',
      };
    }
  }

  // Obtenir un produit par ID
  static Future<Product?> getProductById(String id) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/products/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return Product.fromJson(data['data']);
        }
      }
      return null;
    } catch (e) {
      print('Exception dans getProductById: $e');
      return null;
    }
  }

  // Rechercher des produits
  static Future<List<Product>> searchProducts(String query) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/products?search=$query'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] is List) {
          List<dynamic> productsJson = data['data'];
          List<Product> products = [];
          for (var json in productsJson) {
            try {
              products.add(Product.fromJson(json));
            } catch (e) {
              print('Erreur lors de la création du produit dans search: $e');
            }
          }
          return products;
        }
        return [];
      } else {
        throw Exception('Erreur lors de la recherche: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception dans searchProducts: $e');
      throw Exception('Erreur de réseau: ${e.toString()}');
    }
  }
}