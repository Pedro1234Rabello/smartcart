import "package:flutter/material.dart";

import "../../domain/entities/product.dart";

class ProductFormPage extends StatefulWidget {
  final Product? product;
  final Future<void> Function(Product product)? onSave;
  final Future<String?> Function()? onScanBarcode;

  const ProductFormPage({
    super.key,
    this.product,
    this.onSave,
    this.onScanBarcode,
  });

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _brandController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _imageController;
  late final TextEditingController _ingredientsController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _proteinsController;
  late final TextEditingController _carbsController;
  late final TextEditingController _fatsController;

  String _category = "Outros";
  String _unit = "un";
  bool _isFavorite = false;
  bool _saving = false;

  final List<String> _categories = [
    "Alimentos",
    "Bebidas",
    "Higiene",
    "Limpeza",
    "Hortifruti",
    "Laticínios",
    "Carnes",
    "Outros",
  ];

  final List<String> _units = ["un", "kg", "g", "L", "ml", "pacote", "caixa"];

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    _nameController = TextEditingController(text: product?.name ?? "");
    _brandController = TextEditingController(text: product?.brand ?? "");
    _barcodeController = TextEditingController(text: product?.barcode ?? "");
    _imageController = TextEditingController(text: product?.imageUrl ?? "");
    _ingredientsController = TextEditingController(
      text: product?.ingredients ?? "",
    );

    _caloriesController = TextEditingController(
      text: product?.nutritionInfo?["calories"]?.toString() ?? "",
    );
    _proteinsController = TextEditingController(
      text: product?.nutritionInfo?["proteins"]?.toString() ?? "",
    );
    _carbsController = TextEditingController(
      text: product?.nutritionInfo?["carbohydrates"]?.toString() ?? "",
    );
    _fatsController = TextEditingController(
      text: product?.nutritionInfo?["fat"]?.toString() ?? "",
    );

    if (product != null) {
      _category = _categories.contains(product.category)
          ? product.category
          : "Outros";

      _unit = _units.contains(product.defaultUnit) ? product.defaultUnit : "un";

      _isFavorite = product.isFavorite;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _barcodeController.dispose();
    _imageController.dispose();
    _ingredientsController.dispose();
    _caloriesController.dispose();
    _proteinsController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    if (widget.onScanBarcode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Leitor de código de barras ainda não configurado."),
        ),
      );
      return;
    }

    final barcode = await widget.onScanBarcode!();

    if (barcode != null && mounted) {
      setState(() => _barcodeController.text = barcode);
    }
  }

  double? _parseNumber(String value) {
    final normalized = value.trim().replaceAll(",", ".");
    return normalized.isEmpty ? null : double.tryParse(normalized);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final oldProduct = widget.product;

    final nutritionInfo = <String, dynamic>{};

    final calories = _parseNumber(_caloriesController.text);
    final proteins = _parseNumber(_proteinsController.text);
    final carbs = _parseNumber(_carbsController.text);
    final fats = _parseNumber(_fatsController.text);

    if (calories != null) nutritionInfo["calories"] = calories;
    if (proteins != null) nutritionInfo["proteins"] = proteins;
    if (carbs != null) nutritionInfo["carbohydrates"] = carbs;
    if (fats != null) nutritionInfo["fat"] = fats;

    final product = Product(
      id: oldProduct?.id ?? "",
      name: _nameController.text.trim(),
      category: _category,
      defaultUnit: _unit,
      brand: _brandController.text.trim().isEmpty
          ? null
          : _brandController.text.trim(),
      barcode: _barcodeController.text.trim().isEmpty
          ? null
          : _barcodeController.text.trim(),
      imageUrl: _imageController.text.trim().isEmpty
          ? null
          : _imageController.text.trim(),
      ingredients: _ingredientsController.text.trim().isEmpty
          ? null
          : _ingredientsController.text.trim(),
      nutritionInfo: nutritionInfo.isEmpty ? null : nutritionInfo,
      isFavorite: _isFavorite,
      lastPaidPrice: oldProduct?.lastPaidPrice,
      lastPaidUnit: oldProduct?.lastPaidUnit,
      lastPaidAt: oldProduct?.lastPaidAt,
      createdAt: oldProduct?.createdAt ?? now,
      updatedAt: now,
    );

    if (widget.onSave == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Salvamento ainda não conectado ao repositório."),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await widget.onSave!(product);

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Erro ao salvar produto: $e")));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Editar produto" : "Novo produto"),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(
              label: "Nome do produto",
              controller: _nameController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Informe o nome do produto.";
                }
                return null;
              },
            ),
            _field(label: "Marca (opcional)", controller: _brandController),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: "Categoria",
                border: OutlineInputBorder(),
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(value: category, child: Text(category));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _category = value);
                }
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _unit,
              decoration: const InputDecoration(
                labelText: "Unidade padrão",
                border: OutlineInputBorder(),
              ),
              items: _units.map((unit) {
                return DropdownMenuItem(value: unit, child: Text(unit));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _unit = value);
                }
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _field(
                    label: "Código de barras (opcional)",
                    controller: _barcodeController,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: IconButton.filled(
                    onPressed: _scanBarcode,
                    icon: const Icon(Icons.qr_code_scanner),
                    tooltip: "Escanear código",
                  ),
                ),
              ],
            ),
            _field(
              label: "URL da imagem (opcional)",
              controller: _imageController,
              keyboardType: TextInputType.url,
            ),
            _field(
              label: "Ingredientes (opcional)",
              controller: _ingredientsController,
              maxLines: 4,
            ),
            const SizedBox(height: 8),
            Text(
              "Informações nutricionais (opcional)",
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _field(
              label: "Calorias (kcal)",
              controller: _caloriesController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            _field(
              label: "Proteínas (g)",
              controller: _proteinsController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            _field(
              label: "Carboidratos (g)",
              controller: _carbsController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            _field(
              label: "Gorduras (g)",
              controller: _fatsController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Adicionar aos favoritos"),
              value: _isFavorite,
              onChanged: (value) {
                setState(() => _isFavorite = value);
              },
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                isEditing ? "Salvar alterações" : "Cadastrar produto",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
