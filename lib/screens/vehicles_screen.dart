import 'package:flutter/material.dart';
import '../models/brand.dart';
import '../models/car_model.dart';
import '../models/vehicle.dart';
import '../services/firestore_service.dart';

class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({super.key});

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  final FirestoreService service = FirestoreService();

  final List<String> fuelTypes = ['Gasolina', 'Diesel'];
  final List<String> vehicleTypes = [
    'Turismo',
    'SUV',
    'Pick Up',
    'Hatchback',
    'Camioneta',
  ];

  void showVehicleDialog(List<CarModel> models, {Vehicle? vehicle}) {
    final codeController = TextEditingController(text: vehicle?.code ?? '');
    final plateController = TextEditingController(text: vehicle?.plate ?? '');
    final descriptionController =
        TextEditingController(text: vehicle?.description ?? '');

    String? selectedModelId =
        vehicle?.modelId ?? (models.isNotEmpty ? models.first.id : null);
    String selectedFuelType = vehicle?.fuelType ?? fuelTypes.first;
    String selectedVehicleType = vehicle?.vehicleType ?? vehicleTypes.first;

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: Text(vehicle == null ? 'Agregar Vehículo' : 'Editar Vehículo'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: codeController,
                    decoration: const InputDecoration(labelText: 'Código'),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Ingrese código' : null,
                    enabled: vehicle == null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: plateController,
                    decoration: const InputDecoration(labelText: 'Placa'),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Ingrese placa' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Ingrese descripción'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedModelId,
                    decoration: const InputDecoration(labelText: 'Modelo'),
                    items: models.map((model) {
                      return DropdownMenuItem(
                        value: model.id,
                        child: Text(model.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() {
                        selectedModelId = value;
                      });
                    },
                    validator: (value) =>
                        value == null ? 'Seleccione un modelo' : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedFuelType,
                    decoration: const InputDecoration(labelText: 'Combustible'),
                    items: fuelTypes.map((fuel) {
                      return DropdownMenuItem(
                        value: fuel,
                        child: Text(fuel),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() {
                        selectedFuelType = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedVehicleType,
                    decoration:
                        const InputDecoration(labelText: 'Tipo de vehículo'),
                    items: vehicleTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() {
                        selectedVehicleType = value!;
                      });
                    },
                  ),
                ],
              ),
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

                final newVehicle = Vehicle(
                  id: vehicle?.id ?? codeController.text.trim(),
                  code: codeController.text.trim(),
                  plate: plateController.text.trim(),
                  modelId: selectedModelId!,
                  description: descriptionController.text.trim(),
                  fuelType: selectedFuelType,
                  vehicleType: selectedVehicleType,
                );

                if (vehicle == null) {
                  await service.addVehicle(newVehicle);
                } else {
                  await service.updateVehicle(newVehicle);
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

  Future<void> deleteVehicle(String id) async {
    await service.deleteVehicle(id);
  }

  Widget _infoChip(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
        ),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 13),
            children: [
              TextSpan(
                text: '$label: ',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              TextSpan(
                text: value,
                style: const TextStyle(
                  color: Color(0xFF475569),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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

        return StreamBuilder<List<CarModel>>(
          stream: service.getModels(),
          builder: (context, modelSnapshot) {
            if (!modelSnapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final models = modelSnapshot.data!;

            return Scaffold(
              appBar: AppBar(
                title: const Text('Vehículos'),
              ),
              floatingActionButton: FloatingActionButton(
                onPressed:
                    models.isEmpty ? null : () => showVehicleDialog(models),
                child: const Icon(Icons.add),
              ),
              body: StreamBuilder<List<Vehicle>>(
                stream: service.getVehicles(),
                builder: (context, vehicleSnapshot) {
                  if (!vehicleSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final vehicles = vehicleSnapshot.data!;

                  if (vehicles.isEmpty) {
                    return const Center(
                      child: Text('No hay vehículos registrados'),
                    );
                  }

                  return ListView.builder(
                    itemCount: vehicles.length,
                    itemBuilder: (context, index) {
                      final vehicle = vehicles[index];

                      CarModel? model;
                      Brand? brand;

                      try {
                        model =
                            models.firstWhere((m) => m.id == vehicle.modelId);
                      } catch (_) {}

                      if (model != null) {
                        try {
                          brand = brands.firstWhere(
                            (b) => b.id == model!.brandId,
                          );
                        } catch (_) {}
                      }

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(
                            'Placa: ${vehicle.plate}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _infoChip(
                                  'Modelo',
                                  model?.name ?? 'No encontrado',
                                ),
                                _infoChip(
                                  'Marca',
                                  brand?.name ?? 'No encontrada',
                                ),
                                _infoChip('Combustible', vehicle.fuelType),
                                _infoChip('Tipo', vehicle.vehicleType),
                                _infoChip('Descripción', vehicle.description),
                              ],
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_rounded),
                                onPressed: () => showVehicleDialog(
                                  models,
                                  vehicle: vehicle,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_rounded),
                                onPressed: () => deleteVehicle(vehicle.id),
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
      },
    );
  }
}