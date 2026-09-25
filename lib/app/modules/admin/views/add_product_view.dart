import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:letdem/app/components/custom_snackbar.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/models/product_model.dart';
import '../../../routes/app_pages.dart';
import '../controllers/admin_controller.dart';
import '../../../../config/theme/app_tokens.dart';

class AddProductView extends StatefulWidget {
  const AddProductView({Key? key}) : super(key: key);

  @override
  State<AddProductView> createState() => _AddProductViewState();
}

class _AddProductViewState extends State<AddProductView> {
  static const Color _purple = Violeta.c600;
  static const Color _purpleLight = Violeta.c100;
  static const Color _bg = Color(0xFFF6F7FB);

  final AdminController _ctrl = Get.find<AdminController>();

  ProductModel? _editingProduct;

  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _pointValueCtrl = TextEditingController(text: '500');
  final _originalPriceCtrl = TextEditingController(text: '10.00');
  final _discountCtrl = TextEditingController(text: '50');
  final _imageUrlCtrl = TextEditingController();

  String? _selectedCategory;
  bool _isActive = true;
  bool _esDestacado = false;
  bool _isSaving = false;
  int _stock = 100;
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is ProductModel) {
      _editingProduct = args;
      _nameCtrl.text = args.name;
      _descCtrl.text = args.description;
      _imageUrlCtrl.text = args.image;
      _selectedCategory = args.category.isNotEmpty ? args.category : null;
      // Sin esto, abrir un premio para editarlo borraba su marca y lo
      // despublicaba o lo dejaba sin destacar al guardar.
      _brandCtrl.text = args.brand;
      _isActive = args.isPublished;
      _esDestacado = args.isFeatured;
      _originalPriceCtrl.text = args.originalPrice.toStringAsFixed(2);
      _pointValueCtrl.text = args.discountPrice.toStringAsFixed(0);
      _discountCtrl.text = args.discountPercent.toStringAsFixed(0);
      _stock = args.quantity > 0 ? args.quantity : (args.stock > 0 ? args.stock : 100);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _descCtrl.dispose();
    _pointValueCtrl.dispose();
    _originalPriceCtrl.dispose();
    _discountCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  double get _discountPercent => double.tryParse(_discountCtrl.text) ?? 0;

  double get _marketStrength => (_discountPercent / 100).clamp(0.0, 1.0);

  String get _marketLabel {
    if (_discountPercent < 20) return 'Poco valor';
    if (_discountPercent < 40) return 'Aceptable';
    if (_discountPercent < 60) return 'Buena oferta';
    if (_discountPercent < 80) return 'Muy buena oferta';
    return 'Oferta excelente';
  }

  Color get _marketColor {
    if (_discountPercent < 20) return Colors.red.shade400;
    if (_discountPercent < 40) return Colors.orange;
    if (_discountPercent < 60) return _purple;
    return Colors.green;
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    final originalPrice = double.tryParse(_originalPriceCtrl.text.trim());
    final pointValue = double.tryParse(_pointValueCtrl.text.trim());
    final discount = double.tryParse(_discountCtrl.text.trim()) ?? 0;

    if (name.isEmpty || desc.isEmpty || originalPrice == null || pointValue == null) {
      CustomSnackBar.showCustomErrorSnackBar(
      title: 'Campos obligatorios',
      message: 'Completa nombre, descripción, precio y valor en puntos.',
    );
      return;
    }

    setState(() => _isSaving = true);

    // 1) Crear/editar el producto PRIMERO (el endpoint de imagen exige product_id).
    String? productId;
    if (_editingProduct != null) {
      final payload = <String, dynamic>{
        'name': name,
        'description': desc,
        'price': originalPrice,
        'discount': discount,
        'stock': _stock,
        // El backend escribe la categoria por id (`category`, el nombre, es de
        // solo lectura y se descartaba sin avisar).
        if (_ctrl.idDeCategoria(_selectedCategory ?? '') != null)
          'category_id': _ctrl.idDeCategoria(_selectedCategory ?? ''),
        // La marca y el interruptor de publicado se rellenaban y no se
        // mandaban: cambiarlos aqui no hacia nada.
        'brand': _brandCtrl.text.trim(),
        'is_active': _isActive,
        'is_featured': _esDestacado,
        // Solo se conserva la imagen actual si NO se eligió una nueva (que se
        // sube aparte con el product_id más abajo).
        if (_selectedImage == null && _imageUrlCtrl.text.trim().isNotEmpty)
          'image_url': _imageUrlCtrl.text.trim(),
      };
      final updated = await _ctrl.updateProduct(_editingProduct!.id, payload);
      productId = updated?.id ?? _editingProduct!.id;
    } else {
      final product = ProductModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        image: '',
        name: name,
        description: desc,
        category: _selectedCategory ?? '',
        sku: '${name.replaceAll(' ', '-').toUpperCase()}-${DateTime.now().millisecondsSinceEpoch % 10000}',
        quantity: _stock,
        originalPrice: originalPrice,
        discountPrice: pointValue,
        discountPercent: discount,
        stock: _stock,
        storeId: _ctrl.storeId.value.isNotEmpty ? _ctrl.storeId.value : 'store_1',
        brand: _brandCtrl.text.trim(),
        isPublished: _isActive,
        isFeatured: _esDestacado,
      );
      final created = await _ctrl.addProduct(product);
      productId = created?.id;
    }

    // 2) Con el id ya disponible, subir la imagen (si se eligió una nueva).
    if (_selectedImage != null && productId != null && productId.isNotEmpty) {
      await _ctrl.uploadProductImage(_selectedImage!, productId: productId);
    }

    if (mounted) setState(() => _isSaving = false);
    // Solo salir si se guardó (si falló la creación, productId es null y se
    // queda en el formulario con el error ya mostrado).
    if (productId != null && productId.isNotEmpty) Get.offNamed(Routes.ADMIN);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _topBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isDesktop ? 24 : 16),
              child: isDesktop ? _desktopBody() : _mobileBody(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      color: Colors.white,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: const Icon(Icons.arrow_back, size: 20, color: Gris.c900),
          ),
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _editingProduct != null ? 'Editar premio' : 'Nuevo premio',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Gris.c900),
              ),
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 11),
                  children: [
                    const TextSpan(text: 'Catálogo', style: TextStyle(color: Gris.c500)),
                    const TextSpan(text: ' / ', style: TextStyle(color: Gris.c500)),
                    TextSpan(
                      text: _editingProduct != null ? 'Editar premio' : 'Nuevo premio',
                      style: const TextStyle(color: _purple, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          OutlinedButton(
            onPressed: () => Get.back(),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFDDDDDD)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text('Cancelar', style: TextStyle(color: Gris.c500, fontSize: 13)),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _isSaving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: _purple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: _isSaving
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(
                    _editingProduct != null ? 'Guardar cambios' : 'Guardar premio',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _desktopBody() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: _leftColumn()),
        const SizedBox(width: 20),
        SizedBox(width: 300, child: _rightColumn()),
      ],
    );
  }

  Widget _mobileBody() {
    return Column(
      children: [
        _leftColumn(),
        const SizedBox(height: 16),
        _rightColumn(),
      ],
    );
  }

  // ─── LEFT COLUMN ─────────────────────────────────────────────────────────────

  Widget _leftColumn() {
    return Column(
      children: [
        _basicInfoCard(),
        const SizedBox(height: 16),
        _rewardDetailsCard(),
        const SizedBox(height: 16),
        _inventorySettingsCard(),
      ],
    );
  }

  Widget _basicInfoCard() {
    return _card(
      icon: Icons.info_outline,
      title: 'Datos básicos',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Nombre del premio'),
          const SizedBox(height: 6),
          _field(
            controller: _nameCtrl,
            hint: 'Ej. Café premium de regalo',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Categoría'),
                    const SizedBox(height: 6),
                    Obx(() {
                      final cats = _ctrl.categories
                          .map((c) => c.title)
                          .where((t) => t.isNotEmpty)
                          .toList();
                      return DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        hint: const Text('Elige una categoría', style: TextStyle(fontSize: 13, color: Gris.c500)),
                        decoration: _inputDecoration(),
                        items: cats.isEmpty
                            ? [const DropdownMenuItem(value: 'Otra', child: Text('Otra'))]
                            : cats.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)))).toList(),
                        onChanged: (v) => setState(() => _selectedCategory = v),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Marca'),
                    const SizedBox(height: 6),
                    _field(controller: _brandCtrl, hint: 'Quién lo fabrica o lo firma'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _label('Descripción'),
          const SizedBox(height: 6),
          _field(
            controller: _descCtrl,
            hint: 'Cuenta en qué consiste el premio y cómo se canjea...',
            maxLines: 4,
          ),
        ],
      ),
    );
  }

  Widget _rewardDetailsCard() {
    return _card(
      icon: Icons.card_giftcard_outlined,
      title: 'Detalles del premio',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Coste en puntos'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _pointValueCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: _inputDecoration().copyWith(
                        suffixIcon: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Icon(Icons.star_rounded, color: Estado.aviso, size: 18),
                        ),
                      ),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _purple),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Precio original (€)'),
                    const SizedBox(height: 6),
                    _field(
                      controller: _originalPriceCtrl,
                      hint: '0.00',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Descuento (%)'),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => _showDiscountPicker(),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: _purple,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${_discountPercent.toStringAsFixed(0)}% de descuento',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text('ATRACTIVO DE LA OFERTA',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Gris.c500, letterSpacing: 0.8)),
                        const Spacer(),
                        Text(_marketLabel,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _marketColor)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: _marketStrength,
                      backgroundColor: Gris.c200,
                      valueColor: AlwaysStoppedAnimation<Color>(_marketColor),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _inventorySettingsCard() {
    return _card(
      icon: Icons.inventory_2_outlined,
      title: 'Existencias y ajustes',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Unidades disponibles'),
                    const SizedBox(height: 6),
                    Container(
                      height: 48,
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFDDDDDD)),
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.white,
                      ),
                      child: Row(
                        children: [
                          _stockButton(Icons.remove, () => setState(() { if (_stock > 0) _stock--; })),
                          Expanded(
                            child: Text(
                              '$_stock',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                          ),
                          _stockButton(Icons.add, () => setState(() => _stock++)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _label('Establecimientos'),
          const SizedBox(height: 6),
          Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _branchChip(_ctrl.currentStore.name),
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: _purple, style: BorderStyle.solid),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 14, color: _purple),
                        SizedBox(width: 4),
                        Text('Añadir', style: TextStyle(fontSize: 12, color: _purple, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _stockButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        alignment: Alignment.center,
        child: Icon(icon, size: 18, color: Gris.c900),
      ),
    );
  }

  Widget _branchChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _purple,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w500)),
          const SizedBox(width: 6),
          const Icon(Icons.close, size: 12, color: Colors.white),
        ],
      ),
    );
  }

  // ─── RIGHT COLUMN ─────────────────────────────────────────────────────────────

  Widget _rightColumn() {
    return Column(
      children: [
        _mediaCard(),
        const SizedBox(height: 16),
        _visibilityCard(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _mediaCard() {
    return _card(
      icon: Icons.image_outlined,
      title: 'Imagen',
      child: Column(
        children: [
          // Image preview — priority: local picked > remote URL
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 140,
              decoration: BoxDecoration(
                border: Border.all(color: _purpleLight, width: 2),
                borderRadius: BorderRadius.circular(10),
                color: const Color(0xFFFBF9FF),
              ),
              child: _selectedImageBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.memory(
                        _selectedImageBytes!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    )
                  : _imageUrlCtrl.text.trim().isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: Image.network(
                            _imageUrlCtrl.text.trim(),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (_, __, ___) =>
                                _uploadPlaceholder(),
                          ),
                        )
                      : _uploadPlaceholder(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_library_outlined,
                      size: 16),
                  label: const Text('Galería',
                      style: TextStyle(fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _purple,
                    side: const BorderSide(color: _purple),
                    padding:
                        const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _showImageUrlDialog,
                  icon: const Icon(Icons.link, size: 16),
                  label: const Text('URL',
                      style: TextStyle(fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Gris.c600,
                    side: BorderSide(color: Gris.c300),
                    padding:
                        const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              ...List.generate(2, (i) => Expanded(
                child: Container(
                  margin: const EdgeInsets.only(right: 6),
                  height: 60,
                  decoration: BoxDecoration(
                    color: _purpleLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              )),
              Expanded(
                child: GestureDetector(
                  onTap: _showImageUrlDialog,
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      color: _purpleLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.add, color: _purple),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _uploadPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.cloud_upload_outlined, size: 32, color: Gris.c400),
        const SizedBox(height: 8),
        Text('Arrastra una imagen o haz clic',
            style: TextStyle(fontSize: 12, color: Gris.c500)),
        Text('PNG o JPG, máx. 5 MB',
            style: TextStyle(fontSize: 10, color: Gris.c400)),
      ],
    );
  }

  Widget _visibilityCard() {
    return _card(
      icon: Icons.visibility_outlined,
      title: 'Visibilidad',
      child: Column(
        children: [
          _toggleRow(
            label: 'Publicado',
            subtitle: 'Se ve en la app',
            value: _isActive,
            onChanged: (v) => setState(() => _isActive = v),
          ),
          const Divider(height: 24),
          _toggleRow(
            label: 'Destacado',
            subtitle: 'Sale el primero en la ficha de la tienda',
            value: _esDestacado,
            onChanged: (v) => setState(() => _esDestacado = v),
          ),
        ],
      ),
    );
  }

  Widget _toggleRow({
    required String label,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Gris.c900)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(fontSize: 11, color: Gris.c500)),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: _purple,
        ),
      ],
    );
  }

  Widget _card({required IconData icon, required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Gris.c200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: _purple),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Gris.c900)),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Gris.c700));
  }

  Widget _field({
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged != null ? (v) { onChanged(v); setState(() {}); } : null,
      decoration: _inputDecoration(hint: hint),
      style: const TextStyle(fontSize: 13),
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13, color: Gris.c400),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _purple, width: 1.5),
      ),
    );
  }

  void _showDiscountPicker() {
    final ctrl = TextEditingController(text: _discountCtrl.text);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Descuento (%)'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: _inputDecoration(hint: '0-100'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _purple, foregroundColor: Colors.white,),
            onPressed: () {
              final v = double.tryParse(ctrl.text.trim()) ?? 0;
              setState(() => _discountCtrl.text = v.clamp(0, 100).toStringAsFixed(0));
              Navigator.of(ctx).pop();
            },
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _selectedImage = file;
      _selectedImageBytes = bytes;
    });
  }

  void _showImageUrlDialog() {
    final ctrl = TextEditingController(text: _imageUrlCtrl.text);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('URL de la imagen'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: _inputDecoration(hint: 'https://example.com/image.jpg'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _purple, foregroundColor: Colors.white,),
            onPressed: () {
              setState(() {
                _imageUrlCtrl.text = ctrl.text.trim();
                _selectedImage = null;
                _selectedImageBytes = null;
              });
              Navigator.of(ctx).pop();
            },
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );
  }
}
