import "package:flutter/material.dart";

import "../../domain/entities/product.dart";
import "../../data/datasources/open_food_facts_service.dart";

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

  final OpenFoodFactsService _foodFactsService = OpenFoodFactsService();

  late final TextEditingController _nameController;
  late final TextEditingController _brandController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _imageController;
  late final TextEditingController _ingredientsController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _proteinsController;
  late final TextEditingController _carbsController;
  late final TextEditingController _fatsController;
  late final TextEditingController _priceController;

  String _category = "Outros";
  String _unit = "un";

  DateTime? _purchaseDate;

  bool _isFavorite = false;
  bool _saving = false;
  bool _searchingProduct = false;
  bool _openingDatePicker = false;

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

    _priceController = TextEditingController(
      text: product?.lastPaidPrice?.toString() ?? "",
    );

    _purchaseDate = product?.lastPaidAt;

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
    _priceController.dispose();

    super.dispose();
  }

  // Escaneia e consulta o produto.
  Future<void> _scanBarcode() async {
    if (_searchingProduct || _saving) return;

    if (widget.onScanBarcode == null) {
      _showMessage("Leitor de código de barras ainda não configurado.");
      return;
    }

    try {
      final barcode = await widget.onScanBarcode!();

      if (!mounted || barcode == null || barcode.isEmpty) {
        return;
      }

      _barcodeController.text = barcode;

      setState(() {
        _searchingProduct = true;
      });

      final productData = await _foodFactsService.getProductByBarcode(barcode);

      if (!mounted) return;

      if (productData == null) {
        _showMessage("Produto não encontrado. Preencha os dados manualmente.");
        return;
      }

      _fillProductFields(productData);

      _showMessage("Produto encontrado! Confira os dados.");
    } catch (e) {
      if (!mounted) return;

      _showMessage("Não foi possível consultar o produto.");
    } finally {
      if (mounted) {
        setState(() {
          _searchingProduct = false;
        });
      }
    }
  }

  // Preenche os campos com os dados encontrados.
  void _fillProductFields(Map<String, dynamic> data) {
    final name = data["name"]?.toString() ?? "";
    final brand = data["brand"]?.toString() ?? "";
    final category = data["category"]?.toString() ?? "";
    final unit = data["defaultUnit"]?.toString() ?? "";
    final image = data["imageUrl"]?.toString() ?? "";
    final ingredients = data["ingredients"]?.toString() ?? "";

    if (name.isNotEmpty) {
      _nameController.text = name;
    }

    if (brand.isNotEmpty) {
      _brandController.text = brand;
    }

    if (image.isNotEmpty) {
      _imageController.text = image;
    }

    if (ingredients.isNotEmpty) {
      _ingredientsController.text = ingredients;
    }

    if (_categories.contains(category)) {
      _category = category;
    }

    if (_units.contains(unit)) {
      _unit = unit;
    }

    final nutrition = data["nutritionInfo"];

    if (nutrition is Map) {
      _setNutritionField(_caloriesController, nutrition, [
        "calories",
        "energy-kcal_100g",
      ]);

      _setNutritionField(_proteinsController, nutrition, [
        "proteins",
        "proteins_100g",
      ]);

      _setNutritionField(_carbsController, nutrition, [
        "carbohydrates",
        "carbohydrates_100g",
      ]);

      _setNutritionField(_fatsController, nutrition, ["fat", "fat_100g"]);
    }

    setState(() {});
  }

  void _setNutritionField(
    TextEditingController controller,
    Map nutrition,
    List<String> possibleKeys,
  ) {
    for (final key in possibleKeys) {
      final value = nutrition[key];

      if (value != null) {
        controller.text = value.toString();
        return;
      }
    }
  }

  // Abre o calendário.
  Future<void> _selectPurchaseDate() async {
    if (!mounted || _openingDatePicker) return;

    setState(() {
      _openingDatePicker = true;
    });

    try {
      final today = DateUtils.dateOnly(DateTime.now());

      final initialDate =
          _purchaseDate != null && !_purchaseDate!.isAfter(today)
          ? DateUtils.dateOnly(_purchaseDate!)
          : today;

      final selectedDate = await showDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: DateTime(2000),
        lastDate: today,
        useRootNavigator: true,
        builder: (context, child) {
          return Theme(data: Theme.of(context), child: child!);
        },
      );

      if (!mounted || selectedDate == null) return;

      setState(() {
        _purchaseDate = selectedDate;
      });
    } catch (e) {
      if (mounted) {
        _showMessage("Não foi possível abrir o calendário: $e");
      }
    } finally {
      if (mounted) {
        setState(() {
          _openingDatePicker = false;
        });
      }
    }
  }

  // Formata a data.
  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, "0")}/"
        "${date.month.toString().padLeft(2, "0")}/"
        "${date.year}";
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  double? _parseNumber(String value) {
    final normalized = value.trim().replaceAll(",", ".");

    return normalized.isEmpty ? null : double.tryParse(normalized);
  }

  // Salva o produto.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final oldProduct = widget.product;

    final nutritionInfo = <String, dynamic>{};

    final calories = _parseNumber(_caloriesController.text);
    final proteins = _parseNumber(_proteinsController.text);
    final carbs = _parseNumber(_carbsController.text);
    final fats = _parseNumber(_fatsController.text);
    final price = _parseNumber(_priceController.text);

    if (calories != null) {
      nutritionInfo["calories"] = calories;
    }

    if (proteins != null) {
      nutritionInfo["proteins"] = proteins;
    }

    if (carbs != null) {
      nutritionInfo["carbohydrates"] = carbs;
    }

    if (fats != null) {
      nutritionInfo["fat"] = fats;
    }

    if (_priceController.text.trim().isNotEmpty &&
        (price == null || price < 0)) {
      _showMessage("Informe um preço válido.");
      return;
    }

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
      lastPaidPrice: price ?? oldProduct?.lastPaidPrice,
      lastPaidUnit: price != null ? _unit : oldProduct?.lastPaidUnit,
      lastPaidAt: price != null
          ? (_purchaseDate ?? now)
          : oldProduct?.lastPaidAt,
      createdAt: oldProduct?.createdAt ?? now,
      updatedAt: now,
    );

    if (widget.onSave == null) {
      _showMessage("Salvamento ainda não conectado ao repositório.");
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await widget.onSave!(product);

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        _showMessage("Erro ao salvar produto: $e");
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  // Campo de texto reutilizável.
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
                  setState(() {
                    _category = value;
                  });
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
                  setState(() {
                    _unit = value;
                  });
                }
              },
            ),

            const SizedBox(height: 14),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _field(
                    label: "Código de barras",
                    controller: _barcodeController,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: IconButton.filled(
                    onPressed: _searchingProduct ? null : _scanBarcode,
                    icon: _searchingProduct
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.qr_code_scanner),
                    tooltip: "Escanear e buscar produto",
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Informações da compra.
            Text(
              "Informações da compra",
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            _field(
              label: "Preço pago (R\$)",
              controller: _priceController,
              hint: "Ex.: 12,90",
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),

            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: const Text("Data da compra"),
              subtitle: Text(
                _purchaseDate == null
                    ? "Selecione a data"
                    : _formatDate(_purchaseDate!),
              ),
              trailing: _openingDatePicker
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : IconButton(
                      onPressed: _selectPurchaseDate,
                      icon: const Icon(Icons.edit_calendar),
                    ),
              onTap: _openingDatePicker ? null : _selectPurchaseDate,
            ),

            const SizedBox(height: 12),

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
                setState(() {
                  _isFavorite = value;
                });
              },
            ),

            const SizedBox(height: 9),

            FilledButton.icon(
              onPressed: _saving || _searchingProduct ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                isEditing ? "Salvar alterações" : "Cadastrar produto",
              ),
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }
}
