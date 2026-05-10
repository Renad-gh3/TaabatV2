// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/services/api_service.dart';
import 'dart:async';
import 'package:hijri/hijri_calendar.dart';
import 'package:url_launcher/url_launcher.dart';

class ReminderListScreen extends StatefulWidget {
  const ReminderListScreen({super.key});

  @override
  State<ReminderListScreen> createState() => _ReminderListScreenState();
}

class _ReminderListScreenState extends State<ReminderListScreen> {
  late Timer timer;
  bool isLoading = true;
  List reminders = [];
  List farms = [];
  bool showPage = false;

  @override
  void initState() {
    super.initState();
    loadFarms().then((_) {
      loadReminders();
    });
    showPage = true;

    timer = Timer.periodic(const Duration(seconds: 30), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  void loadReminders() async {
    final data = await ApiService.getReminders();

    data.sort((a, b) {
      final dateA = a['date_sent'];
      final dateB = b['date_sent'];

      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;

      final da = DateTime.parse(dateA.toString());
      final db = DateTime.parse(dateB.toString());

      return da.compareTo(db);
    });

    if (!mounted) return;

    setState(() {
      reminders = data;
      isLoading = false;
    });
  }

  Future<void> loadFarms() async {
    try {
      final data = await ApiService.getMyFarms();
      setState(() {
        farms = data;
      });
      // ignore: empty_catches
    } catch (e) {}
  }

  String getFarmName(int? id) {
    if (id == null) return "-";

    final farm = farms.firstWhere(
      (f) => f['farm_id'] == id,
      orElse: () => null,
    );

    return farm != null ? farm['name'] : "-";
  }

  Color _getFruitColor(String fruit) {
    switch (fruit.toLowerCase()) {
      case "apple":
        return Colors.red;
      case "banana":
        return const Color.fromARGB(255, 249, 236, 116);
      case "orange":
        return Colors.orange;
      case "grape":
        return Colors.purple;
      case "kiwi":
        return Colors.green;
      case "strawberry":
        return const Color.fromARGB(255, 238, 145, 138);
      case "lemon":
        return const Color.fromARGB(255, 255, 238, 85);
      case "date(medjool)":
        return Colors.brown;
      case "date(aseel)":
        return Colors.brown;
      case "date(sukkari)":
        return const Color.fromARGB(255, 210, 90, 46);
      default:
        return Colors.green;
    }
  }

  void _showReminderDetails(BuildContext context, dynamic r) {
    final tr = AppLocalizations.of(context)!;

    final date = DateTime.parse(r['date_sent']);
    final time =
        "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.6,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              /// IMAGE + FARM NAME
              Expanded(
                flex: 3,
                child: Stack(
                  children: [
                    /// IMAGE
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      child:
                          r['image_url'] != null &&
                              r['image_url'].toString() != 'null' &&
                              r['image_url'].toString().isNotEmpty
                          ? Image.network(
                              r['image_url'].toString().startsWith('http')
                                  ? r['image_url']
                                  : "${ApiService.baseUrl}${r['image_url']}",
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.contain,
                            )
                          : Container(
                              color: Colors.grey.shade300,
                              child: const Center(
                                child: Icon(Icons.image, size: 60),
                              ),
                            ),
                    ),

                    /// FARM NAME RIBBON
                    Positioned(
                      top: 24,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12),
                          ),
                        ),
                        child: Text(
                          r['farm_name'] ?? "-",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    ///VIEW LOCATION (circle)
                    Positioned(
                      top: 24,
                      left: 0.5,

                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            color: Colors.orange,
                            shape: BoxShape.circle,
                          ),
                          child: GestureDetector(
                            onTap: () async {
                              final farm = farms.firstWhere(
                                (f) => f['farm_id'] == r['farm_id'],
                                orElse: () => null,
                              );

                              if (farm != null &&
                                  farm['latitude'] != null &&
                                  farm['longitude'] != null) {
                                final lat = farm['latitude'];
                                final lng = farm['longitude'];

                                final url = Uri.parse(
                                  "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
                                );

                                if (await canLaunchUrl(url)) {
                                  await launchUrl(url);
                                }
                              }
                            },
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.white,
                              size: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              /// DETAILS
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// 1st row (name + view + DELETE buttons )
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              r['fruit_name'],
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          /// VIEW BUTTON
                          SizedBox(
                            width: 80,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                elevation: 0,
                                side: const BorderSide(color: Colors.green),
                                minimumSize: const Size(0, 36),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(
                                Icons.visibility,
                                color: Colors.green,
                                size: 15,
                              ),
                              label: Text(
                                tr.view,
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontSize: 13,
                                ),
                              ),
                              onPressed: () {
                                final imagePath = r['image_url'];
                                if (imagePath == null ||
                                    imagePath.toString().isEmpty ||
                                    imagePath.toString() == 'null') {
                                  return;
                                }
                                final imageUrl =
                                    imagePath.toString().startsWith('http')
                                    ? imagePath
                                    : "${ApiService.baseUrl}$imagePath";

                                showDialog(
                                  context: context,
                                  builder: (_) => Dialog(
                                    child: InteractiveViewer(
                                      child: Image.network(imageUrl),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 6),

                          /// DELETE BUTTON
                          SizedBox(
                            width: 80,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                elevation: 0,
                                side: const BorderSide(color: Colors.red),
                                minimumSize: const Size(0, 36),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 15,
                              ),
                              label: Text(
                                tr.delete,

                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 13,
                                ),
                              ),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (_) {
                                    return Dialog(
                                      backgroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Icon(
                                                  Icons.warning,
                                                  color: Colors.orange,
                                                  size: 26,
                                                ),
                                                const SizedBox(height: 8),

                                                Text(
                                                  tr.delete,
                                                  style: const TextStyle(
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ],
                                            ),

                                            const SizedBox(height: 8),

                                            Text(tr.confirmToDelete),

                                            const SizedBox(height: 16),

                                            Row(
                                              children: [
                                                Expanded(
                                                  child: OutlinedButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child: Text(
                                                      tr.cancel,
                                                      style: const TextStyle(
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: ElevatedButton(
                                                    style:
                                                        ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              Colors.red,
                                                        ),
                                                    onPressed: () async {
                                                      await ApiService.deleteReminder(
                                                        r['reminder_id'],
                                                      );

                                                      Navigator.pop(context);
                                                      Navigator.pop(context);

                                                      loadReminders();
                                                    },
                                                    child: Text(tr.delete),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 2),

                      /// ROW 2 (DATE)
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Text(tr.harvestDate),

                                const SizedBox(width: 6),

                                Container(
                                  width: 2,
                                  height: 14,
                                  color: Colors.grey,
                                ),

                                const SizedBox(width: 6),

                                Text(r['date_sent']),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      /// NOTE BOX (FULL WIDTH - SHORT HEIGHT)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          (r['message'] ?? "").isNotEmpty
                              ? r['message']
                              : tr.noNotes,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String formatTime(Duration diff) {
    final tr = AppLocalizations.of(context)!;

    if (diff.isNegative) return "0";

    String result;

    if (diff.inDays > 0) {
      result = "${diff.inDays} ${tr.days}";
    } else if (diff.inHours > 0) {
      result = "${diff.inHours} ${tr.hours}";
    } else {
      result = "${diff.inMinutes} ${tr.minutes}";
    }

    if (Localizations.localeOf(context).languageCode == 'ar') {
      result = toArabicNumbers(result);
    }

    return result;
  }

  /// Makkah time
  String _getCurrentTime() {
    final now = DateTime.now().toUtc().add(const Duration(hours: 3));
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');

    String time = "$h:$m";

    if (Localizations.localeOf(context).languageCode == 'ar') {
      time = toArabicNumbers(time);
    }

    return time;
  }

  String _getWeekDay() {
    final now = DateTime.now().toUtc().add(const Duration(hours: 3));
    final tr = AppLocalizations.of(context)!;

    final days = [tr.sun, tr.mon, tr.tue, tr.wed, tr.thu, tr.fri, tr.sat];

    return days[now.weekday % 7];
  }

  String _getMonthYear() {
    final now = DateTime.now().toUtc().add(const Duration(hours: 3));
    final tr = AppLocalizations.of(context)!;

    final months = [
      tr.january,
      tr.february,
      tr.march,
      tr.april,
      tr.may,
      tr.june,
      tr.july,
      tr.august,
      tr.september,
      tr.october,
      tr.november,
      tr.december,
    ];

    String result = "${months[now.month - 1]} ${now.year}";

    if (Localizations.localeOf(context).languageCode == 'ar') {
      result = toArabicNumbers(result);
    }

    return result;
  }

  String _getHijriDate() {
    final hijri = HijriCalendar.now();

    final tr = AppLocalizations.of(context)!;

    final arabMonthMap = [
      tr.muharram,
      tr.safar,
      tr.rabiAlAwwal,
      tr.rabiAlAkhir,
      tr.jumadaAlAwwal,
      tr.jumadaAlAkhir,
      tr.shaban,
      tr.ramadan,
      tr.shawwal,
      tr.dhuAlQidah,
      tr.dhuAlHijjah,
    ];

    String result =
        "${hijri.hDay} ${arabMonthMap[hijri.hMonth - 1]} ${hijri.hYear}";

    if (Localizations.localeOf(context).languageCode == 'ar') {
      result = toArabicNumbers(result);
    }

    return result;
  }

  String toArabicNumbers(String input) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    for (int i = 0; i < 10; i++) {
      input = input.replaceAll(english[i], arabic[i]);
    }
    return input;
  }

  List get activeReminders {
    final now = DateTime.now();
    return reminders.where((r) {
      final d = DateTime.parse(r['date_sent']);
      return d.isAfter(now);
    }).toList();
  }

  List get todayReminders {
    final now = DateTime.now();
    return reminders.where((r) {
      final d = DateTime.parse(r['date_sent']);
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }).toList();
  }

  List get pastReminders {
    final now = DateTime.now();
    return reminders.where((r) {
      final d = DateTime.parse(r['date_sent']);
      return d.isBefore(now);
    }).toList();
  }

  Widget _buildSection(String title, List data) {
    if (data.isEmpty) return const SizedBox();
    const SizedBox(height: 10);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            /// Seprate line
            const SizedBox(height: 5),

            Expanded(
              child: Container(
                height: 2,
                width: 2,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: data.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 9,
            mainAxisSpacing: 9,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, i) {
            final r = data[i];
            final date = DateTime.parse(r['date_sent']);
            final diff = date.difference(DateTime.now());
            const SizedBox(height: 10);

            return _buildReminderCard(r, diff);
          },
        ),
      ],
    );
  }

  Widget _buildReminderCard(dynamic r, Duration diff) {
    final tr = AppLocalizations.of(context)!;
    final color = _getFruitColor(r['fruit_name']);

    return GestureDetector(
      onTap: () async {
        if (!(r['is_read'] ?? false)) {
          await ApiService.markReminderAsRead(r['reminder_id']);
          r['is_read'] = true;
        }

        if (!mounted) return;

        _showReminderDetails(context, r);

        loadReminders();
      },
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),

        child: Column(
          children: [
            /// TOP COLOR BAR
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    /// NAME + DATE
                    Column(
                      children: [
                        Text(
                          r['fruit_name'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 2),

                        Text(
                          r['date_sent'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),

                    /// TIMER BOX
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 3,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            formatTime(diff),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: diff.isNegative
                                  ? Colors.grey
                                  : Colors.green,
                            ),
                          ),
                          Text(tr.left, style: const TextStyle(fontSize: 9)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),

      // ===== AppBar =====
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
              tr.setReminder,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),

      //Body
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, showPage ? -50 : 0, 0),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : reminders.isEmpty
            ? Center(child: Text(tr.noReminders))
            : Column(
                children: [
                  Container(
                    height: 170,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                      ),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(35),
                      ),
                    ),
                  ),

                  /// the big card for date
                  Transform.translate(
                    offset: const Offset(0, -40),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          /// Left
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 35,
                                      decoration: BoxDecoration(
                                        color: const Color.fromARGB(
                                          255,
                                          214,
                                          234,
                                          215,
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.05,
                                            ),
                                            blurRadius: 14,
                                          ),
                                        ],
                                      ),

                                      alignment: Alignment.center,
                                      child: Text(
                                        "${DateTime.now().day}",
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 10),
                                    //Melady date
                                    Text(
                                      _getMonthYear(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color.fromARGB(
                                          255,
                                          114,
                                          114,
                                          114,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),

                                //Hijri date
                                Text(
                                  _getHijriDate(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          /// RIGHT
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getWeekDay(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color.fromARGB(255, 96, 139, 103),
                                ),
                              ),
                              Text(
                                _getCurrentTime(),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(255, 96, 139, 103),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  //Reminders grid
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      children: [
                        _buildSection(tr.upcoming, activeReminders),
                        _buildSection(tr.current, todayReminders),
                        _buildSection(tr.expired, pastReminders),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
