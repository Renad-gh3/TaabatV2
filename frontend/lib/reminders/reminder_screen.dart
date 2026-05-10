import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/services/notification_service.dart';
import 'package:frontend/reminders/reminder_list_screen.dart';
import 'package:frontend/services/api_service.dart';

class ReminderScreen extends StatefulWidget {
  final String fruitName;
  final Uint8List? imageBytes;
  final File? imageFile;
  final int? farmId;

  const ReminderScreen({
    super.key,
    required this.fruitName,
    this.imageFile,
    this.imageBytes,
    this.farmId,
  });

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  List farms = [];
  int? selectedFarmId;
  bool isLoadingFarms = true;
  bool showFarmError = false;
  bool isSaving = false;

  String? uploadedImageUrl;
  DateTime? bloomDate;

  final TextEditingController messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedFarmId = widget.farmId;
    loadFarms();
  }

  void loadFarms() async {
    try {
      final data = await ApiService.getMyFarms();
      if (!mounted) return;
      setState(() {
        farms = data;
        isLoadingFarms = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoadingFarms = false;
      });
    }
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  Future<void> _saveReminder() async {
    final tr = AppLocalizations.of(context)!;

    try {
      if (selectedFarmId == null) {
        setState(() {
          showFarmError = true;
        });
        return;
      }

      setState(() {
        isSaving = true;
      });

      if (widget.imageBytes != null) {
        uploadedImageUrl = await ApiService.uploadImage(
          widget.imageBytes,
          fileName: "reminder_${DateTime.now().millisecondsSinceEpoch}.png",
        );
      } else if (widget.imageFile != null) {
        uploadedImageUrl = await ApiService.uploadImage(widget.imageFile);
      }

      final savedReminder = await ApiService.addReminder(
        fruitName: widget.fruitName,
        farmId: selectedFarmId,
        imageUrl: uploadedImageUrl,
        message: messageController.text,
        bloomDate: bloomDate?.toIso8601String().split('T').first,

        // مؤقتًا إلى أن تربطونها بالطقس الحقيقي من المزرعة/الموقع
        avgTemp: 30.0,
        humidity: null,
      );

      final String? reminderDateText =
          savedReminder["date_sent"]?.toString() ??
          savedReminder["date"]?.toString();

      if (reminderDateText != null && !kIsWeb) {
        final reminderDate = DateTime.parse(reminderDateText);

        await NotificationService.schedule(
          id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          title: widget.fruitName,
          body: tr.notifying,
          date: reminderDate,
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ReminderListScreen()),
      );
    } catch (e) {
      debugPrint(e.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr.failedLoadReminders)));
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  String _formatDate(DateTime date) {
    return date.toIso8601String().split('T').first;
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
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
              tr.reminders,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),

      body: Column(
        children: [
          Container(
            height: 140,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            alignment: Alignment.center,
            child: Text(
              tr.fillReminderData,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -30),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              constraints: const BoxConstraints(maxHeight: 240),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: widget.imageBytes != null
                                  ? Image.memory(
                                      widget.imageBytes!,
                                      fit: BoxFit.contain,
                                    )
                                  : widget.imageFile != null
                                  ? Image.file(
                                      widget.imageFile!,
                                      fit: BoxFit.contain,
                                    )
                                  : const Padding(
                                      padding: EdgeInsets.all(40),
                                      child: Icon(
                                        Icons.image_not_supported_outlined,
                                        size: 50,
                                        color: Colors.grey,
                                      ),
                                    ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Center(
                          child: Column(
                            children: [
                              Text(
                                widget.fruitName,
                                style: const TextStyle(
                                  fontSize: 24,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        tr.selectFarm,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.star_border_outlined,
                                        size: 12,
                                        color: Colors.orange,
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 2),

                                  Text(
                                    tr.mandatory,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  DropdownButtonFormField<int>(
                                    isExpanded: true,
                                    value: selectedFarmId,
                                    items: farms.map<DropdownMenuItem<int>>((
                                      f,
                                    ) {
                                      return DropdownMenuItem<int>(
                                        value: f['farm_id'],
                                        child: Text(
                                          f['name'],
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      setState(() {
                                        selectedFarmId = val;
                                        showFarmError = false;
                                      });
                                    },
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: Colors.grey.shade100,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 16,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none,
                                      ),
                                      errorText:
                                          showFarmError &&
                                              selectedFarmId == null
                                          ? tr.selectFarmRequired
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 14),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          tr.floweringDate,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Tooltip(
                                        message: tr.floweringDateInfo,
                                        child: const Icon(
                                          Icons.info_outline,
                                          size: 18,
                                          color: Colors.orange,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 2),

                                  Text(
                                    tr.optional,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  GestureDetector(
                                    onTap: () async {
                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime(2020),
                                        lastDate: DateTime.now(),
                                      );

                                      if (picked != null) {
                                        setState(() {
                                          bloomDate = picked;
                                        });
                                      }
                                    },
                                    child: Container(
                                      height: 56,
                                      alignment: Alignment.centerLeft,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        bloomDate != null
                                            ? _formatDate(bloomDate!)
                                            : tr.floweringDateHint,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: bloomDate != null
                                              ? Colors.black
                                              : Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Text(tr.note),
                        const SizedBox(height: 6),

                        TextField(
                          controller: messageController,
                          maxLines: 1,
                          minLines: 1,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                onPressed: isSaving ? null : _saveReminder,
                                child: isSaving
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        tr.saveChanges,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                              ),
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.orange),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                onPressed: () {
                                  messageController.clear();
                                  setState(() {
                                    selectedFarmId = null;
                                    bloomDate = null;
                                    showFarmError = false;
                                  });
                                },
                                child: Text(
                                  tr.clear,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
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
            ),
          ),
        ],
      ),
    );
  }
}
