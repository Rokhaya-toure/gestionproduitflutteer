// Page de liste des produits - Format Mobile 2 colonnes avec CRUD dynamique
import 'package:flutter/material.dart';
import 'package:gestion_produit/LoginPage.dart';
import 'package:gestion_produit/models/Product.dart';
import 'package:gestion_produit/services/ProductService.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class ProductListPage extends StatefulWidget {
  @override
  _ProductListPageState createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  List<Product> products = [];
  List<Product> filteredProducts = [];
  bool isLoading = true;
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  // Charger tous les produits
  Future<void> _loadProducts() async {
    setState(() => isLoading = true);
    try {
      final loadedProducts = await ProductService.getAllProducts();
      setState(() {
        products = loadedProducts;
        filteredProducts = loadedProducts;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print('Erreur détaillée: $e'); // Debug
      _showErrorSnackBar('Erreur lors du chargement: ${e.toString()}');
    }
  }

  // Rechercher des produits
  void _searchProducts(String query) {
    setState(() {
      searchQuery = query;
      if (query.isEmpty) {
        filteredProducts = products;
      } else {
        filteredProducts = products.where((product) =>
          product.name.toLowerCase().contains(query.toLowerCase()) ||
          product.description.toLowerCase().contains(query.toLowerCase()) ||
          product.categorie.toLowerCase().contains(query.toLowerCase())
        ).toList();
      }
    });
  }

  // Dialog pour ajouter un nouveau produit
  void _showAddProductDialog() {
    final _nameController = TextEditingController();
    final _descriptionController = TextEditingController();
    final _priceController = TextEditingController();
    final _categoryController = TextEditingController();
    final _stockController = TextEditingController();
    File? _selectedImage;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: Row(
                children: [
                  Icon(Icons.add_circle, color: Colors.green[600]),
                  SizedBox(width: 10),
                  Text('Ajouter un produit'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Image picker
                    GestureDetector(
                      onTap: () async {
                        final picker = ImagePicker();
                        final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                        if (pickedFile != null) {
                          setDialogState(() {
                            _selectedImage = File(pickedFile.path);
                          });
                        }
                      },
                      child: Container(
                        height: 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _selectedImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(_selectedImage!, fit: BoxFit.cover),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                                  Text('Ajouter une image', style: TextStyle(color: Colors.grey)),
                                ],
                              ),
                      ),
                    ),
                    SizedBox(height: 15),
                    _buildTextField(_nameController, 'Nom du produit', Icons.shopping_bag),
                    SizedBox(height: 15),
                    _buildTextField(_descriptionController, 'Description', Icons.description),
                    SizedBox(height: 15),
                    _buildTextField(_priceController, 'Prix', Icons.attach_money, TextInputType.number),
                    SizedBox(height: 15),
                    _buildTextField(_categoryController, 'Catégorie', Icons.category),
                    SizedBox(height: 15),
                    _buildTextField(_stockController, 'Stock', Icons.inventory, TextInputType.number),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (_nameController.text.isNotEmpty &&
                        _descriptionController.text.isNotEmpty &&
                        _priceController.text.isNotEmpty &&
                        _categoryController.text.isNotEmpty &&
                        _stockController.text.isNotEmpty) {
                      Navigator.of(context).pop();
                      await _createProduct(
                        _nameController.text,
                        _descriptionController.text,
                        _priceController.text,
                        _categoryController.text,
                        _stockController.text,
                        _selectedImage,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Ajouter'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Dialog pour modifier un produit
  void _showEditDialog(Product product) {
    final _nameController = TextEditingController(text: product.name);
    final _descriptionController = TextEditingController(text: product.description);
    final _priceController = TextEditingController(text: product.price);
    final _categoryController = TextEditingController(text: product.categorie);
    final _stockController = TextEditingController(text: product.stock.toString());
    File? _selectedImage;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: Row(
                children: [
                  Icon(Icons.edit, color: Colors.blue[600]),
                  SizedBox(width: 10),
                  Text('Modifier le produit'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Image picker
                    GestureDetector(
                      onTap: () async {
                        final picker = ImagePicker();
                        final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                        if (pickedFile != null) {
                          setDialogState(() {
                            _selectedImage = File(pickedFile.path);
                          });
                        }
                      },
                      child: Container(
                        height: 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _selectedImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(_selectedImage!, fit: BoxFit.cover),
                              )
                            : product.image != null && product.image!.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(product.image!, fit: BoxFit.cover),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                                      Text('Modifier l\'image', style: TextStyle(color: Colors.grey)),
                                    ],
                                  ),
                      ),
                    ),
                    SizedBox(height: 15),
                    _buildTextField(_nameController, 'Nom du produit', Icons.shopping_bag),
                    SizedBox(height: 15),
                    _buildTextField(_descriptionController, 'Description', Icons.description),
                    SizedBox(height: 15),
                    _buildTextField(_priceController, 'Prix', Icons.attach_money, TextInputType.number),
                    SizedBox(height: 15),
                    _buildTextField(_categoryController, 'Catégorie', Icons.category),
                    SizedBox(height: 15),
                    _buildTextField(_stockController, 'Stock', Icons.inventory, TextInputType.number),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await _updateProduct(
                      product.id,
                      _nameController.text,
                      _descriptionController.text,
                      _priceController.text,
                      _categoryController.text,
                      _stockController.text,
                      _selectedImage,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Sauvegarder'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Créer un nouveau produit
  Future<void> _createProduct(String nom, String description, String prix, 
      String categorie, String stock, File? image) async {
    _showLoadingDialog();
    try {
      final result = await ProductService.createProduct(
        nom: nom,
        description: description,
        prix: prix,
        categorie: categorie,
        stock: stock,
        image: image,
      );
      Navigator.of(context).pop(); // Fermer le dialog de loading
      
      if (result['success']) {
        _showSuccessSnackBar(result['message']);
        await _loadProducts(); // Recharger la liste
      } else {
        _showErrorSnackBar(result['message']);
      }
    } catch (e) {
      Navigator.of(context).pop();
      _showErrorSnackBar('Erreur lors de la création: ${e.toString()}');
    }
  }

  // Modifier un produit
  Future<void> _updateProduct(String id, String nom, String description, 
      String prix, String categorie, String stock, File? image) async {
    _showLoadingDialog();
    try {
      final result = await ProductService.updateProduct(
        id: id,
        nom: nom,
        description: description,
        prix: prix,
        categorie: categorie,
        stock: stock,
        image: image,
      );
      Navigator.of(context).pop(); // Fermer le dialog de loading
      
      if (result['success']) {
        _showSuccessSnackBar(result['message']);
        await _loadProducts(); // Recharger la liste
      } else {
        _showErrorSnackBar(result['message']);
      }
    } catch (e) {
      Navigator.of(context).pop();
      _showErrorSnackBar('Erreur lors de la modification: ${e.toString()}');
    }
  }

  // Supprimer un produit
  void _deleteProduct(Product product) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.red),
              SizedBox(width: 10),
              Text('Confirmer la suppression'),
            ],
          ),
          content: Text('Êtes-vous sûr de vouloir supprimer "${product.name}" ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _performDelete(product.id);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  // Effectuer la suppression
  Future<void> _performDelete(String id) async {
    _showLoadingDialog();
    try {
      final result = await ProductService.deleteProduct(id);
      Navigator.of(context).pop(); // Fermer le dialog de loading
      
      if (result['success']) {
        _showSuccessSnackBar(result['message']);
        await _loadProducts(); // Recharger la liste
      } else {
        _showErrorSnackBar(result['message']);
      }
    } catch (e) {
      Navigator.of(context).pop();
      _showErrorSnackBar('Erreur lors de la suppression: ${e.toString()}');
    }
  }

  // Widget TextField réutilisable
  Widget _buildTextField(TextEditingController controller, String label, 
      IconData icon, [TextInputType? keyboardType]) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        prefixIcon: Icon(icon),
      ),
    );
  }

  // Widget pour créer une carte de produit
  Widget _buildProductCard(Product product, int index) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image du produit
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: _getProductColor(index),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Stack(
                children: [
                  // Image ou icône
                  Center(
                    child: product.image != null && product.image!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(12),
                              topRight: Radius.circular(12),
                            ),
                            child: Image.network(
                              product.image!,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  _getProductIcon(index),
                                  color: Colors.white,
                                  size: 40,
                                );
                              },
                            ),
                          )
                        : Icon(
                            _getProductIcon(index),
                            color: Colors.white,
                            size: 40,
                          ),
                  ),
                  // Badge stock
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Stock ${product.stock}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Informations du produit
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Nom du produit
                  Text(
                    product.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Colors.grey[800],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  // Prix et catégorie
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${product.price} €',
                        style: TextStyle(
                          color: Colors.blue[600],
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        product.categorie,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),

                  // Boutons d'action
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        child: IconButton(
                          onPressed: () => _showEditDialog(product),
                          icon: Icon(Icons.edit, size: 16),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.blue[50],
                            foregroundColor: Colors.blue[600],
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      Container(
                        width: 30,
                        height: 30,
                        child: IconButton(
                          onPressed: () => _deleteProduct(product),
                          icon: Icon(Icons.delete, size: 16),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.red[50],
                            foregroundColor: Colors.red[600],
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Dialogs utilitaires
  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text("Chargement..."),
            ],
          ),
        );
      },
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Gestion Produits',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue[600],
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadProducts,
          ),
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // En-tête avec compteur et barre de recherche
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue[600],
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mes Produits',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '${filteredProducts.length} produits disponibles',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 15),
                // Barre de recherche
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _searchProducts,
                    decoration: InputDecoration(
                      hintText: 'Rechercher un produit...',
                      prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _searchProducts('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Contenu principal
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : filteredProducts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox, size: 80, color: Colors.grey[400]),
                            SizedBox(height: 20),
                            Text(
                              searchQuery.isNotEmpty
                                  ? 'Aucun produit trouvé pour "$searchQuery"'
                                  : 'Aucun produit disponible',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : Padding(
                        padding: EdgeInsets.all(16),
                        child: GridView.builder(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.8,
                          ),
                          itemCount: filteredProducts.length,
                          itemBuilder: (context, index) {
                            return _buildProductCard(filteredProducts[index], index);
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddProductDialog,
        backgroundColor: Colors.blue[600],
        icon: Icon(Icons.add, color: Colors.white),
        label: Text(
          'Ajouter',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Color _getProductColor(int index) {
    final colors = [
      Colors.grey[600]!,
      Colors.orange[600]!,
      Colors.purple[600]!,
      Colors.green[600]!,
      Colors.blue[600]!,
      Colors.red[600]!,
    ];
    return colors[index % colors.length];
  }

  IconData _getProductIcon(int index) {
    final icons = [
      Icons.speaker,
      Icons.headphones,
      Icons.camera_alt,
      Icons.headset_mic,
      Icons.smartphone,
      Icons.videocam,
    ];
    return icons[index % icons.length];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}