// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:frontend/utils/fruit_translator.dart';
import 'package:geolocator/geolocator.dart';
import '../../l10n/app_localizations.dart';
import 'package:frontend/services/api_service.dart';
import '../../moldels/farm_model.dart';
import 'package:frontend/services/maps/pick_location_map.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

class AddEditFarmScreen extends StatefulWidget {
  final Farm? farm;
  const AddEditFarmScreen({super.key, this.farm});

  @override
  State<AddEditFarmScreen> createState() => _AddEditFarmScreenState();
}

class _AddEditFarmScreenState extends State<AddEditFarmScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController locationController;
  late TextEditingController farmAgeController;
  late TextEditingController productionController;

  bool isOpen = true;
  bool isOrganic = false;

  double? _farmLat;
  double? _farmLng;
  bool _gettingLocation = false;

  String? existingImageUrl;

  // Predefined list of fruits
  final List<String> allFruits = [
    'Apple',
    'Banana',
    'Majdool Dates',
    'Asil Dates',
    'Sukary Dates',
    'Orange',
    'Kiwi',
    'Grapes',
    'Strawberry',
    'Lemon',
  ];

  List<String> selectedFruits = [];
  List<Map<String, dynamic>> savedCrops = [];

  XFile? farmImage;
  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final farm = widget.farm;

    nameController = TextEditingController(text: farm?.name ?? '');
    locationController = TextEditingController(text: farm?.location ?? '');
    farmAgeController = TextEditingController(
      text: farm?.foundedYear?.toString() ?? '',
    );
    productionController = TextEditingController();

    selectedFruits = farm?.fruits ?? [];

    isOpen = farm?.isOpen ?? false; // default =Invisible

    _farmLat = farm?.latitude;
    _farmLng = farm?.longitude;

    existingImageUrl = farm?.imageUrl ?? "";

    //To load crops only if edit
    if (farm != null) {
      _loadCrops(farm.farmId);
    }
  }

  void _updateProduction() {
    final total = savedCrops.fold<int>(
      0,
      (sum, c) => sum + (int.tryParse(c['quantity'].toString()) ?? 0),
    );

    productionController.text = total.toString();
  }

  Future<void> _loadCrops(int farmId) async {
    final data = await ApiService.getFarmCrops(farmId);

    if (!mounted) return;

    setState(() {
      savedCrops = data.map<Map<String, dynamic>>((c) {
        return {
          "name": c['name'],
          "quantity":
              int.tryParse(
                c['quantityController']?.text ?? c['quantity'].toString(),
              ) ??
              0,
          "harvestDate": c['harvest_date'],
          "image_url": c['image_url'],
          "image": null,
          "imageBytes": null,

          "isEditing": false,
          "nameController": TextEditingController(text: c['name']),
          "quantityController": TextEditingController(
            text: c['quantity'].toString(),
          ),
        };
      }).toList();
    });
    _updateProduction();
  }

  @override
  void dispose() {
    nameController.dispose();
    locationController.dispose();
    //cropController.dispose();
    farmAgeController.dispose();
    super.dispose();
  }

  void _addCrop() {
    final tr = AppLocalizations.of(context)!;

    if (selectedFruits.isEmpty) {
      _showError(tr.selectAtLeastOneFruit);
      return;
    }

    setState(() {
      savedCrops.insert(0, {
        "name": null,
        "quantity": 0,
        "harvestDate": null,
        "image": null,
        "imageBytes": null,
        "image_url": "",
        "isEditing": true,
        "quantityController": TextEditingController(),
        //By default it is open, then it closed and re-open when editing
      });
    });
    _updateProduction();
  }

  void _saveCrop(Map crop) {
    final tr = AppLocalizations.of(context)!;

    // ===== VALIDATION =====
    if (crop['name'] == null || crop['name'].toString().isEmpty) {
      _showError(tr.cropNameRequired);
      return;
    }

    if (crop['quantity'] == null || crop['quantity'].toString().isEmpty) {
      _showError(tr.quantityRequired);
      return;
    }

    if (crop['harvestDate'] == null || crop['harvestDate'].toString().isEmpty) {
      _showError(tr.harvestDateRequired);
      return;
    }

    if (crop['image'] == null) {
      _showError(tr.imageRequired);
      return;
    }

    // ===== SAVE =====
    setState(() {
      crop['isEditing'] = false;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(tr.cropSavedSuccess)));
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  // ================= GRADIENT SWITCH =================
  Widget gradientSwitch({
    required bool value,
    required Function(bool) onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 60,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: value
              ? const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                )
              : LinearGradient(colors: [Colors.grey[400]!, Colors.grey[500]!]),
        ),
        child: Align(
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _ensureLocationPermission() async {
    final tr = AppLocalizations.of(context)!;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (!mounted) return false;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr.locationPermissionDenied)));
      return false;
    }
    return true;
  }

  Future<void> _useCurrentLocationForFarm() async {
    final tr = AppLocalizations.of(context)!;
    final ok = await _ensureLocationPermission();
    if (!ok) return;

    setState(() => _gettingLocation = true);

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (!mounted) return;
      setState(() {
        _farmLat = pos.latitude;
        _farmLng = pos.longitude;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${tr.farmGpsSet}: $_farmLat, $_farmLng')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr.couldNotGetLocation)));
    } finally {
      if (mounted) setState(() => _gettingLocation = false);
    }
  }

  Future<void> _pickLocationFromMap() async {
    final tr = AppLocalizations.of(context)!;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PickLocationMap()),
    );

    if (result == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr.noLocationSelected)));
      return;
    }

    // picked المفروض يكون LatLng
    setState(() {
      _farmLat = (result as LatLng).latitude;
      _farmLng = (result).longitude;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${tr.farmGpsSet}: $_farmLat, $_farmLng')),
    );
  }

  Widget gradientButton({
    required VoidCallback? onPressed,
    required IconData icon,
    required String label,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
        ),
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white),
        label: Text(label, style: const TextStyle(color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildCropCard(Map crop) {
    final tr = AppLocalizations.of(context)!;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.green.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        // ==== NAME ====
        children: [
          DropdownButtonFormField<String>(
            value: selectedFruits.contains(crop['name']) ? crop['name'] : null,
            items: selectedFruits.map((fruit) {
              return DropdownMenuItem(
                value: fruit,
                child: Text(FruitTranslator.translate(fruit, tr)),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                crop['name'] = val;
              });
            },
            decoration: _greenInput(tr.cropName),
          ),

          const SizedBox(height: 10),

          // ==== QUANTITY + DATE PICKER ====
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  keyboardType: TextInputType.number,
                  decoration: _greenInput(tr.quantity),
                  onChanged: (val) => crop['quantity'] = val,
                ),
              ),

              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  readOnly: true,
                  decoration: _greenInput(tr.harvestDate).copyWith(
                    suffixIcon: const Icon(Icons.calendar_today_outlined),
                  ),
                  controller: TextEditingController(
                    text: crop['harvestDate'] ?? '',
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );

                    if (picked != null) {
                      setState(() {
                        crop['harvestDate'] = picked.toString().split(" ")[0];
                      });
                    }
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ==== BUTTONS ====
          Column(
            children: [
              Row(
                children: [
                  // === SAVE ===
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _saveCrop(crop),
                      icon: const Icon(Icons.check, size: 18),
                      label: Text(tr.saveCrop),
                      style: _greenButtonStyle(),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // ==== IMAGE PICKER ====
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final picker = ImagePicker();
                        final picked = await picker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 70,
                          maxWidth: 1200,
                          maxHeight: 1200,
                        );
                        if (picked != null) {
                          if (kIsWeb) {
                            final bytes = await picked.readAsBytes();
                            setState(() {
                              crop['imageBytes'] = bytes;
                              crop['image'] = picked;
                            });
                          } else {
                            setState(() {
                              crop['image'] = File(picked.path);
                            });
                          }
                        }
                      },
                      icon: const Icon(Icons.image_outlined, size: 18),
                      label: Text(tr.uploadImage),
                      style: _greenOutlineButtonStyle(),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (crop['image'] != null)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: kIsWeb
                          // === WEB ===
                          ? Image.memory(
                              crop['imageBytes'],
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          // === MOBILE ===
                          : Image.file(
                              File(crop['image'].path),
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                    ),

                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            crop['image'] = null;
                            crop['imageBytes'] = null;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(6),
                          child: const Icon(
                            Icons.close_outlined,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedFarmFields() {
    final tr = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ===== صورة المزرعة =====
        Text(tr.farmImage, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        _imagePickerBox(),

        const SizedBox(height: 16),

        // ===== عمر المزرعة =====
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: farmAgeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: tr.farmAge,
                  floatingLabelStyle: TextStyle(
                    fontSize: 11,
                    color: Colors.green[700],
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.green[800]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.green[700]!.withOpacity(0.5),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),

            // ===== الإنتاج السنوي =====
            Expanded(
              child: TextFormField(
                controller: productionController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: tr.annualProduction,
                  floatingLabelStyle: TextStyle(
                    fontSize: 11,
                    color: Colors.green[700],
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.green[800]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.green[700]!.withOpacity(0.5),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),

        // ===== المحاصيل الديناميكية =====
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr.cropsDetails,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            IconButton(
              onPressed: _addCrop,
              icon: const Icon(Icons.add_circle, color: Colors.green),
            ),
          ],
        ),

        const SizedBox(height: 10),

        if (savedCrops.isNotEmpty) ...[
          const SizedBox(height: 10),

          Column(
            children: savedCrops.map((c) {
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.92, end: 1).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.elasticOut,
                        ),
                      ),
                      child: child,
                    ),
                  );
                },

                child: Container(
                  key: ValueKey("${c['isEditing']}-${c['isDeleting']}"),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: c['isEditing']
                          ? Colors.green
                          : Colors.green.shade200,
                      width: c['isEditing'] ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 6,
                      ),
                    ],
                  ),

                  child: c['isEditing'] == true
                      ? _buildEditableCrop(c)
                      : _buildCollapsedCrop(c),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildCollapsedCrop(Map<String, dynamic> c) {
    final tr = AppLocalizations.of(context)!;

    return Row(
      children: [
        Container(
          width: 5,
          height: 45,
          decoration: BoxDecoration(
            color: Colors.green[700],
            borderRadius: BorderRadius.circular(4),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c['name'] ?? "",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),

        // صورة صغيرة
        if (c['image'] != null ||
            (c['image_url'] != null && c['image_url'].toString().isNotEmpty))
          Container(
            width: 40,
            height: 40,
            margin: const EdgeInsets.only(right: 6),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: c['image'] != null
                  ? (kIsWeb
                        ? Image.memory(c['imageBytes'], fit: BoxFit.cover)
                        : Image.file(File(c['image'].path), fit: BoxFit.cover))
                  : Image.network(
                      "${ApiService.baseUrl}${c['image_url']}",
                      fit: BoxFit.cover,
                    ),
            ),
          ),

        // edit
        IconButton(
          icon: const Icon(Icons.edit, color: Colors.blueGrey),
          onPressed: () {
            setState(() {
              c['isEditing'] = true;
            });
          },
        ),

        // delete
        IconButton(
          icon: const Icon(
            Icons.delete,
            color: Color.fromARGB(255, 209, 73, 63),
          ),
          onPressed: () {
            setState(() {
              savedCrops.remove(c);
            });
            _updateProduction();
          },
        ),
      ],
    );
  }

  Widget _buildEditableCrop(Map<String, dynamic> c) {
    final tr = AppLocalizations.of(context)!;

    DateTime? selectedDate = c['harvestDate'] != null
        ? DateTime.tryParse(c['harvestDate'])
        : null;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 3,
              child: DropdownButtonFormField<String>(
                value: selectedFruits.contains(c['name']) ? c['name'] : null,
                items: selectedFruits.map((fruit) {
                  return DropdownMenuItem(
                    value: fruit,
                    child: Text(FruitTranslator.translate(fruit, tr)),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    c['name'] = val;
                  });
                },
                decoration: InputDecoration(labelText: tr.cropName),
              ),
            ),

            const SizedBox(height: 8),

            Expanded(
              flex: 1,
              child: TextField(
                controller: c['quantityController'],
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: tr.quantity),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        //2nd row, date & image
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: GestureDetector(
                onTap: () async {
                  final picked = await picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 70,
                    maxWidth: 1200,
                    maxHeight: 1200,
                  );

                  if (picked != null) {
                    if (kIsWeb) {
                      final bytes = await picked.readAsBytes();
                      setState(() {
                        c['image'] = picked;
                        c['imageBytes'] = bytes;
                      });
                    } else {
                      setState(() {
                        c['image'] = File(picked.path);
                      });
                    }
                  }
                },
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child:
                      (c['image'] != null ||
                          (c['image_url'] != null &&
                              c['image_url'].toString().isNotEmpty))
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: c['image'] != null
                              ? (kIsWeb
                                    ? Image.memory(
                                        c['imageBytes'],
                                        fit: BoxFit.cover,
                                      )
                                    : Image.file(
                                        File(c['image'].path),
                                        fit: BoxFit.cover,
                                      ))
                              : Image.network(
                                  "${ApiService.baseUrl}${c['image_url']}",
                                  fit: BoxFit.cover,
                                ),
                        )
                      : Icon(Icons.add_a_photo, color: Colors.green[700]),
                ),
              ),
            ),
            const SizedBox(width: 10),

            Expanded(
              flex: 2,
              child: Column(
                children: [
                  Text(
                    selectedDate != null
                        ? selectedDate.toString().split(" ")[0]
                        : tr.harvestDate,
                  ),

                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );

                      if (picked != null) {
                        setState(() {
                          c['harvestDate'] = picked.toString().split(" ")[0];
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // الأزرار
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    c['isDeleting'] = true;
                  });

                  Future.delayed(const Duration(milliseconds: 250), () {
                    setState(() {
                      c['isDeleting'] = true;
                    });

                    Future.delayed(const Duration(milliseconds: 250), () {
                      setState(() {
                        savedCrops.remove(c);
                      });
                    });
                  });
                },
                child: Text(tr.cancel),
              ),
            ),

            const SizedBox(width: 8),

            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  final name = c['name'];
                  final qty = int.tryParse(c['quantityController'].text) ?? 0;

                  if (name == null || qty == 0) return;

                  setState(() {
                    c['quantity'] = qty;
                    c['isEditing'] = false; // collapse
                  });

                  _updateProduction();
                },

                style:
                    ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[800],
                      elevation: 6,
                      shadowColor: Colors.green.withOpacity(0.35),

                      padding: const EdgeInsets.symmetric(vertical: 14),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ).copyWith(
                      overlayColor: MaterialStateProperty.all(
                        Colors.white.withOpacity(0.08), // ripple softer
                      ),
                    ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check, size: 18, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      tr.saveCrop,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  InputDecoration _greenInput(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.green[700]),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.green[800]!),
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.green[700]!.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(12),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  ButtonStyle _greenButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.green[800],
      foregroundColor: const Color.fromARGB(255, 239, 247, 240),
      padding: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  ButtonStyle _greenOutlineButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: const Color.fromARGB(255, 239, 247, 240),
      foregroundColor: Colors.green[800],
      side: BorderSide(color: Colors.green.shade400),
      padding: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _imagePickerBox() {
    return GestureDetector(
      onTap: _pickFarmImage,
      child: Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.shade400),
        ),

        child: _buildFarmImageContent(),
      ),
    );
  }

  Widget _buildFarmImageContent() {
    if (farmImage != null) {
      if (kIsWeb && farmImageBytes != null) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(farmImageBytes!, fit: BoxFit.cover),
        );
      } else {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(File(farmImage!.path), fit: BoxFit.cover),
        );
      }
    }

    if (existingImageUrl != null && existingImageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          "${ApiService.baseUrl}$existingImageUrl",
          fit: BoxFit.cover,
        ),
      );
    }

    return Icon(Icons.add_a_photo, size: 40, color: Colors.green[700]);
  }

  Uint8List? farmImageBytes;
  Future<void> _pickFarmImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (picked != null) {
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() {
          farmImage = picked;
          farmImageBytes = bytes;
        });
      } else {
        setState(() {
          farmImage = picked;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),

      // ===== AppBar =====
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            title: Text(
              widget.farm == null ? tr.addFarm : tr.editFarm,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
      // ================= BODY =================
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ================= FARM NAME =================
                TextFormField(
                  controller: nameController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return tr.farmNameRequired;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: tr.farmName,
                    labelStyle: TextStyle(color: Colors.green[700]),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.green[800]!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.green[700]!.withOpacity(0.5),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ================= LOCATION =================
                TextFormField(
                  controller: locationController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return tr.locationRequired;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: tr.location,
                    labelStyle: TextStyle(color: Colors.green[700]),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.green[800]!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.green[700]!.withOpacity(0.5),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // ================= GPS =================
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tr.farmLocationGps,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: gradientButton(
                        onPressed: _gettingLocation
                            ? null
                            : _useCurrentLocationForFarm,
                        icon: Icons.my_location,
                        label: _gettingLocation
                            ? tr.getting
                            : tr.currentLocation,
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: gradientButton(
                        onPressed: _pickLocationFromMap,
                        icon: Icons.map,
                        label: tr.pickOnMap,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Text(
                    _farmLat == null || _farmLng == null
                        ? tr.noGpsSelected
                        : '${tr.selected}: $_farmLat , $_farmLng',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),

                const SizedBox(height: 20),
                // ================= FRUITS =================
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tr.selectFruits,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),

                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: allFruits.map((fruit) {
                    final isSelected = selectedFruits.contains(fruit);
                    return FilterChip(
                      label: Text(
                        FruitTranslator.translate(fruit, tr),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.green[800],
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: Colors.green[700],
                      backgroundColor: const Color.fromARGB(255, 239, 247, 240),
                      checkmarkColor: Colors.white,
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            if (!selectedFruits.contains(fruit)) {
                              selectedFruits.add(fruit);
                            }
                          } else {
                            selectedFruits.remove(fruit);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // ================= ARCHIVE SWITCH =================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr.visibleToShoppers,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          tr.disableArchiveFarm,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    gradientSwitch(
                      value: isOpen,
                      onChanged: (val) {
                        setState(() {
                          isOpen = val;
                        });
                      },
                    ),
                  ],
                ),

                if (isOpen) ...[
                  const SizedBox(height: 20),
                  _buildAdvancedFarmFields(),
                ],
                const SizedBox(height: 30),

                // ================= BUTTONS =================
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        // ================= Cancel BUTTON =================
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade400),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(tr.cancel),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          // Validate form
                          if (!_formKey.currentState!.validate()) return;

                          // Validate fruits
                          if (selectedFruits.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(tr.selectAtLeastOneFruit),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          try {
                            if (_farmLat == null || _farmLng == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(tr.pleaseSetFarmGps),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }

                            String? imageUrl;
                            if (widget.farm == null) {
                              if (farmImage != null) {
                                if (kIsWeb) {
                                  imageUrl = await ApiService.uploadImage(
                                    farmImageBytes,
                                    fileName: farmImage!.name,
                                  );
                                } else {
                                  imageUrl = await ApiService.uploadImage(
                                    farmImage!,
                                  );
                                }
                              }

                              await ApiService.addFarm(
                                name: nameController.text.trim(),
                                location: locationController.text.trim(),
                                fruits: selectedFruits,
                                isOpen: isOpen,
                                latitude: _farmLat!,
                                longitude: _farmLng!,
                                crops: await Future.wait(
                                  savedCrops.map((c) async {
                                    String imageUrl = c['image_url'] ?? "";

                                    if (c['image'] != null) {
                                      if (kIsWeb) {
                                        if (c['imageBytes'] != null) {
                                          imageUrl =
                                              await ApiService.uploadImage(
                                                c['imageBytes'],
                                                fileName: c['image'].name,
                                              );
                                        }
                                      } else {
                                        imageUrl = await ApiService.uploadImage(
                                          c['image'],
                                        );
                                      }
                                    }
                                    return {
                                      "name":
                                          c['nameController']?.text ??
                                          c['name'],
                                      "quantity":
                                          int.tryParse(
                                            c['quantityController']?.text ??
                                                c['quantity'].toString(),
                                          ) ??
                                          0,
                                      "harvest_date": c['harvestDate'] != null
                                          ? c['harvestDate'].toString().split(
                                              ' ',
                                            )[0]
                                          : "",
                                      "image_url": imageUrl,
                                      "isEditing": false,
                                    };
                                  }).toList(),
                                ),
                                foundedYear:
                                    int.tryParse(farmAgeController.text) ?? 0,
                                imageUrl: imageUrl ?? " ",
                              );
                              _updateProduction();
                            } else {
                              if (farmImage != null) {
                                if (kIsWeb) {
                                  imageUrl = await ApiService.uploadImage(
                                    farmImageBytes,
                                    fileName: farmImage!.name,
                                  );
                                } else {
                                  imageUrl = await ApiService.uploadImage(
                                    farmImage!,
                                  );
                                }
                              }
                              await ApiService.updateFarm(
                                farmId: widget.farm!.farmId,
                                name: nameController.text.trim(),
                                location: locationController.text.trim(),
                                fruits: selectedFruits,
                                isOpen: isOpen,
                                latitude: _farmLat!,
                                longitude: _farmLng!,
                                imageUrl: imageUrl,
                                foundedYear: int.tryParse(
                                  farmAgeController.text,
                                ),

                                crops: savedCrops.map((c) {
                                  return {
                                    "name": c['name'],
                                    "quantity":
                                        int.tryParse(
                                          c['quantityController']?.text ??
                                              c['quantity'].toString(),
                                        ) ??
                                        0,
                                    "harvest_date": c['harvestDate'],
                                    "image_url": c['image_url'] ?? "",
                                  };
                                }).toList(),
                              );
                              _updateProduction();
                            }

                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(tr.farmAddedSuccess)),
                            );

                            Navigator.pop(context);
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Error: $e")),
                            );
                          }
                        },

                        // ================= SAVE BUTTON =================
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[800],
                          elevation: 6,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shadowColor: Colors.green.withOpacity(0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          tr.saveFarm,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
