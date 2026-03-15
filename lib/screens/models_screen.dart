import 'package:flutter/material.dart';
import '../models/brand.dart';
import '../models/car_model.dart';
import '../services/firestore_service.dart';

class ModelsScreen extends StatefulWidget {
  const ModelsScreen({super.key});

  @override
  State<ModelsScreen> createState() => _ModelsScreenState();
}

class _ModelsScreenState extends State<ModelsScreen> {
  final FirestoreService service = FirestoreService();

  void showModelDialog(List<Brand> brands, {CarModel? model}) {
    final codeController = TextEditingController(text: model?.code ?? '');
    final nameController = TextEditingController(text: model?.name ?? '');
    String? selectedBrandId =
        model?.brandId ?? (brands.isNotEmpty ? brands.first.id : null);

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: Text(model == null ? 'Agregar Modelo' : 'Editar Modelo'),
          contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: codeController,
                  decoration: const InputDecoration(labelText: 'Código'),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Ingrese código' : null,
                  enabled: model == null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Ingrese nombre' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedBrandId,
                  decoration: const InputDecoration(labelText: 'Marca'),
                  items: brands.map((brand) {
                    return DropdownMenuItem(
                      value: brand.id,
                      child: Text(brand.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setModalState(() {
                      selectedBrandId = value;
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Seleccione una marca' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final newModel = CarModel(
                  id: model?.id ?? codeController.text.trim(),
                  code: codeController.text.trim(),
                  name: nameController.text.trim(),
                  brandId: selectedBrandId!,
                );

                if (model == null) {
                  await service.addModel(newModel);
                } else {
                  await service.updateModel(newModel);
                }

                if (mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> deleteModel(String id) async {
    await service.deleteModel(id);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Brand>>(
      stream: service.getBrands(),
      builder: (context, brandSnapshot) {
        if (!brandSnapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final brands = brandSnapshot.data!;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Modelos'),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: brands.isEmpty ? null : () => showModelDialog(brands),
            child: const Icon(Icons.add),
          ),
          body: StreamBuilder<List<CarModel>>(
            stream: service.getModels(),
            builder: (context, modelSnapshot) {
              if (!modelSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final models = modelSnapshot.data!;

              if (models.isEmpty) {
                return const Center(child: Text('No hay modelos registrados'));
              }

              return ListView.builder(
                itemCount: models.length,
                itemBuilder: (context, index) {
                  final model = models[index];

                  String brandName = 'Marca no encontrada';
                  try {
                    brandName =
                        brands.firstWhere((b) => b.id == model.brandId).name;
                  } catch (_) {}

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      title: Text(
                        model.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Código: ${model.code}\nMarca: $brandName',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_rounded),
                            onPressed: () =>
                                showModelDialog(brands, model: model),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_rounded),
                            onPressed: () => deleteModel(model.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}