import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dev_mobile_flutter_miage/activity_repository.dart';
import 'package:dev_mobile_flutter_miage/image_classifier.dart';
import 'package:dev_mobile_flutter_miage/image_picker_service.dart';

class AddActivityPage extends StatefulWidget {
  const AddActivityPage({
    super.key,
    required this.activityRepository,
    this.imagePickerService,
    this.imageClassifier,
  });

  final ActivityRepository activityRepository;
  final ImagePickerService? imagePickerService;
  final ActivityImageClassifier? imageClassifier;

  @override
  State<AddActivityPage> createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _maxPeopleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  PickedImageData? _selectedImage;
  String? _encodedImageUrl;
  bool _isClassifying = false;
  bool _isSubmitting = false;
  int _classifyGeneration = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _locationController.dispose();
    _maxPeopleController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onPickImagePressed() async {
    if (_isSubmitting) {
      return;
    }

    final picker = widget.imagePickerService ?? DefaultImagePickerService();
    PickedImageData? picked;
    try {
      picked = await picker.pickImage();
    } catch (error) {
      debugPrint('Error picking image: $error');
      if (mounted) {
        _showSnackBar("Impossible de sélectionner l'image.");
      }
      return;
    }

    if (picked == null || !mounted) {
      return;
    }

    String dataUri;
    try {
      dataUri = encodeImageToDataUri(
        picked.bytes,
        mimeType: picked.mimeType,
      );
    } on FormatException catch (error) {
      debugPrint('Error encoding image: $error');
      if (mounted) {
        _showSnackBar(error.message);
      }
      return;
    }

    final generation = ++_classifyGeneration;
    setState(() {
      _selectedImage = picked;
      _encodedImageUrl = dataUri;
      _isClassifying = true;
    });

    final classifier =
        widget.imageClassifier ?? const DefaultActivityImageClassifier();
    String category;
    try {
      category = await classifier.classify(
        picked.bytes,
        fileName: picked.fileName,
      );
    } catch (error) {
      debugPrint('Error classifying image: $error');
      category = await const HeuristicActivityImageClassifier().classify(
        picked.bytes,
        fileName: picked.fileName,
      );
    }

    if (!mounted || generation != _classifyGeneration) {
      return;
    }

    setState(() {
      _categoryController.text = category;
      _isClassifying = false;
    });
  }

  Future<void> _onSubmitPressed() async {
    if (_isSubmitting || _isClassifying) {
      return;
    }

    final imageUrl = _encodedImageUrl ?? '';
    final title = _titleController.text.trim();
    final category = _categoryController.text.trim();
    final location = _locationController.text.trim();
    final maxPeople = int.tryParse(_maxPeopleController.text.trim());
    final priceText = _priceController.text.trim();
    final price = double.tryParse(priceText);

    if (imageUrl.isEmpty) {
      _showSnackBar('Veuillez choisir une image.');
      return;
    }
    if (title.isEmpty) {
      _showSnackBar('Veuillez saisir un titre.');
      return;
    }
    if (category.isEmpty) {
      _showSnackBar("La catégorie doit être définie à partir de l'image.");
      return;
    }
    if (location.isEmpty) {
      _showSnackBar('Veuillez saisir un lieu.');
      return;
    }
    if (maxPeople == null || maxPeople <= 0) {
      _showSnackBar('Veuillez saisir un nombre maximum de personnes valide.');
      return;
    }
    if (priceText.isEmpty || price == null) {
      _showSnackBar('Veuillez saisir un prix valide.');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await widget.activityRepository.addActivity(
        Activity(
          id: '',
          title: title,
          location: location,
          price: price,
          imageUrl: imageUrl,
          category: category,
          maxPeople: maxPeople,
        ),
      );
      if (!mounted) {
        return;
      }
      _showSnackBar('Activité ajoutée');
      Navigator.of(context).pop(true);
    } catch (error) {
      debugPrint('Error adding activity: $error');
      if (!mounted) {
        return;
      }
      _showSnackBar("Impossible d'ajouter l'activité.");
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Widget _buildImagePreview(ColorScheme colorScheme, ThemeData theme) {
    final selected = _selectedImage;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
          border: Border.all(color: colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        child: selected == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 44,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Aucune image sélectionnée',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              )
            : Image.memory(
                selected.bytes,
                fit: BoxFit.cover,
                width: double.infinity,
                height: 180,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    size: 44,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.inversePrimary,
        title: const Text('Ajouter une activité'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildImagePreview(colorScheme, theme),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      key: const Key('add_activity_pick_image_button'),
                      onPressed: _isSubmitting ? null : _onPickImagePressed,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Choisir une image'),
                    ),
                  ),
                  if (_isClassifying) ...[
                    const SizedBox(height: 10),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 4),
                    Text(
                      "Analyse de l'image en cours...",
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('add_activity_title_field'),
                    controller: _titleController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Titre',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('add_activity_category_field'),
                    controller: _categoryController,
                    readOnly: true,
                    enableInteractiveSelection: false,
                    decoration: InputDecoration(
                      labelText: 'Catégorie',
                      hintText:
                          "Définie automatiquement lors de l'envoi de l'image",
                      border: const OutlineInputBorder(),
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('add_activity_location_field'),
                    controller: _locationController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Lieu',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('add_activity_max_people_field'),
                    controller: _maxPeopleController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nombre maximum de personnes',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('add_activity_price_field'),
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Prix',
                      suffixText: '€',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      key: const Key('add_activity_submit_button'),
                      onPressed: (_isSubmitting || _isClassifying)
                          ? null
                          : _onSubmitPressed,
                      child: const Text('Valider'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
