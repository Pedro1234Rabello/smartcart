import "package:flutter/material.dart";

import "../../../../app/theme/app_colors.dart";
import "../../domain/entities/product.dart";
import "../../data/datasources/open_food_facts_service.dart";
import "../../presentation/widgets/product_form_widget.dart";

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
  final _foodFactsService = OpenFoodFactsService();

  late final TextEditingController _name;
  late final TextEditingController _brand;
  late final TextEditingController _barcode;
  late final TextEditingController _image;
  late final TextEditingController _ingredients;
  late final TextEditingController _calories;
  late final TextEditingController _proteins;
  late final TextEditingController _carbs;
  late final TextEditingController _fats;
  late final TextEditingController _price;

  final List<String> _categories = [
    "Hortifruti",
    "Mercearia",
    "Carnes e peixes",
    "Laticínios",
    "Padaria",
    "Bebidas",
    "Congelados",
    "Higiene pessoal",
    "Limpeza",
    "Outros",
  ];

  final List<String> _units = ["un", "kg", "g", "L", "ml", "pacote", "caixa"];

  String _category = "Outros";
  String _unit = "un";

  DateTime? _purchaseDate;

  bool _isFavorite = false;
  bool _saving = false;
  bool _searching = false;
  bool _openingDate = false;

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    final product = widget.product;

    _name = TextEditingController(text: product?.name ?? "");
    _brand = TextEditingController(text: product?.brand ?? "");
    _barcode = TextEditingController(text: product?.barcode ?? "");
    _image = TextEditingController(text: product?.imageUrl ?? "");
    _ingredients = TextEditingController(text: product?.ingredients ?? "");

    _calories = TextEditingController(
      text: product?.nutritionInfo?["calories"]?.toString() ?? "",
    );

    _proteins = TextEditingController(
      text: product?.nutritionInfo?["proteins"]?.toString() ?? "",
    );

    _carbs = TextEditingController(
      text: product?.nutritionInfo?["carbohydrates"]?.toString() ?? "",
    );

    _fats = TextEditingController(
      text: product?.nutritionInfo?["fat"]?.toString() ?? "",
    );

    _price = TextEditingController(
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
    _name.dispose();
    _brand.dispose();
    _barcode.dispose();
    _image.dispose();
    _ingredients.dispose();
    _calories.dispose();
    _proteins.dispose();
    _carbs.dispose();
    _fats.dispose();
    _price.dispose();

    super.dispose();
  }

  void _message(String message) {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _scanBarcode() async {
    if (_searching || _saving) return;

    if (widget.onScanBarcode == null) {
      _message("Leitor de código de barras não configurado.");
      return;
    }

    try {
      final barcode = await widget.onScanBarcode!();

      if (!mounted || barcode == null || barcode.trim().isEmpty) {
        return;
      }

      _barcode.text = barcode.trim();

      setState(() => _searching = true);

      final data = await _foodFactsService.getProductByBarcode(barcode.trim());

      if (!mounted) return;

      if (data == null) {
        _message("Produto não encontrado. Preencha os dados manualmente.");
        return;
      }

      _fillProductFields(data);

      _message("Produto encontrado! Confira os dados.");
    } catch (_) {
      _message("Não foi possível consultar o produto.");
    } finally {
      if (mounted) {
        setState(() => _searching = false);
      }
    }
  }

  void _fillProductFields(Map<String, dynamic> data) {
    if (!mounted) return;

    void fill(TextEditingController controller, String key) {
      final value = data[key]?.toString() ?? "";

      if (value.trim().isNotEmpty) {
        controller.text = value;
      }
    }

    fill(_name, "name");
    fill(_brand, "brand");
    fill(_image, "imageUrl");
    fill(_ingredients, "ingredients");

    final category = data["category"]?.toString() ?? "";
    final unit = data["defaultUnit"]?.toString() ?? "";

    if (_categories.contains(category)) {
      _category = category;
    }

    if (_units.contains(unit)) {
      _unit = unit;
    }

    final nutrition = data["nutritionInfo"];

    if (nutrition is Map) {
      _fillNutrition(_calories, nutrition, ["calories", "energy-kcal_100g"]);

      _fillNutrition(_proteins, nutrition, ["proteins", "proteins_100g"]);

      _fillNutrition(_carbs, nutrition, [
        "carbohydrates",
        "carbohydrates_100g",
      ]);

      _fillNutrition(_fats, nutrition, ["fat", "fat_100g"]);
    }

    setState(() {});
  }

  void _fillNutrition(
    TextEditingController controller,
    Map nutrition,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = nutrition[key];

      if (value != null) {
        controller.text = value.toString();
        return;
      }
    }
  }

  Future<void> _selectDate() async {
    if (_openingDate || !mounted) return;

    setState(() => _openingDate = true);

    try {
      final today = DateUtils.dateOnly(DateTime.now());

      final initial = _purchaseDate != null && !_purchaseDate!.isAfter(today)
          ? DateUtils.dateOnly(_purchaseDate!)
          : today;

      final selected = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(2000),
        lastDate: today,
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppColors.primary,
                surface: AppColors.surface,
              ),
            ),
            child: child!,
          );
        },
      );

      if (mounted && selected != null) {
        setState(() => _purchaseDate = selected);
      }
    } catch (_) {
      _message("Não foi possível abrir o calendário.");
    } finally {
      if (mounted) {
        setState(() => _openingDate = false);
      }
    }
  }

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, "0")}/"
        "${date.month.toString().padLeft(2, "0")}/"
        "${date.year}";
  }

  double? _number(String value) {
    final normalized = value.trim().replaceAll(",", ".");

    if (normalized.isEmpty) return null;

    final number = double.tryParse(normalized);

    if (number == null || !number.isFinite) {
      return null;
    }

    return number;
  }

  Map<String, dynamic>? _nutritionInfo() {
    final values = {
      "calories": _number(_calories.text),
      "proteins": _number(_proteins.text),
      "carbohydrates": _number(_carbs.text),
      "fat": _number(_fats.text),
    };

    final result = <String, dynamic>{};

    values.forEach((key, value) {
      if (value != null) {
        result[key] = value;
      }
    });

    return result.isEmpty ? null : result;
  }

  Product _createProduct() {
    final now = DateTime.now();
    final old = widget.product;
    final price = _number(_price.text);

    return Product(
      id: old?.id ?? "",
      name: _name.text.trim(),
      category: _category,
      defaultUnit: _unit,
      brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(),
      barcode: _barcode.text.trim().isEmpty ? null : _barcode.text.trim(),
      imageUrl: _image.text.trim().isEmpty ? null : _image.text.trim(),
      ingredients: _ingredients.text.trim().isEmpty
          ? null
          : _ingredients.text.trim(),
      nutritionInfo: _nutritionInfo(),
      isFavorite: _isFavorite,
      lastPaidPrice: price ?? old?.lastPaidPrice,
      lastPaidUnit: price != null ? _unit : old?.lastPaidUnit,
      lastPaidAt: price != null ? (_purchaseDate ?? now) : old?.lastPaidAt,
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
    );
  }

  bool _validateNutrition() {
    final fields = {
      "Calorias": _calories,
      "Proteínas": _proteins,
      "Carboidratos": _carbs,
      "Gorduras": _fats,
    };

    for (final entry in fields.entries) {
      final value = entry.value.text.trim();

      if (value.isEmpty) continue;

      final number = _number(value);

      if (number == null || number < 0) {
        _message("Informe um valor válido para ${entry.key.toLowerCase()}.");
        return false;
      }
    }

    return true;
  }

  Future<void> _save() async {
    if (_saving || _searching) return;

    if (!_formKey.currentState!.validate()) return;

    if (!_validateNutrition()) return;

    final priceText = _price.text.trim();
    final price = _number(_price.text);

    if (priceText.isNotEmpty && (price == null || price < 0)) {
      _message("Informe um preço válido.");
      return;
    }

    if (widget.onSave == null) {
      _message("Salvamento ainda não conectado ao repositório.");
      return;
    }

    setState(() => _saving = true);

    try {
      await widget.onSave!(_createProduct());

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      _message("Erro ao salvar produto: $e");
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.product != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          editing ? "Editar produto" : "Novo produto",
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ProductFormWidget(
            name: _name,
            brand: _brand,
            barcode: _barcode,
            image: _image,
            ingredients: _ingredients,
            calories: _calories,
            proteins: _proteins,
            carbs: _carbs,
            fats: _fats,
            price: _price,
            categories: _categories,
            units: _units,
            category: _category,
            unit: _unit,
            purchaseDate: _purchaseDate == null
                ? "Selecione a data"
                : _formatDate(_purchaseDate!),
            isFavorite: _isFavorite,
            searching: _searching,
            saving: _saving,
            openingDate: _openingDate,
            editing: editing,
            onCategoryChanged: (value) {
              setState(() => _category = value);
            },
            onUnitChanged: (value) {
              setState(() => _unit = value);
            },
            onFavoriteChanged: (value) {
              setState(() => _isFavorite = value);
            },
            onScan: _scanBarcode,
            onSelectDate: _selectDate,
            onSave: _save,
          ),
        ),
      ),
    );
  }
}
