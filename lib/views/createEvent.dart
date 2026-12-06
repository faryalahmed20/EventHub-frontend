import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/constants/colors.dart';
import 'package:eventhub/controller/categoryController.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class Createevent extends StatefulWidget {
  const Createevent({super.key});

  @override
  State<Createevent> createState() => _CreateeventState();
}

class _CreateeventState extends State<Createevent> {
  final eventController = TextEditingController();
  final descriptionController = TextEditingController();
  final venueController = TextEditingController();
  final ticketController = TextEditingController();
  final amountController = TextEditingController();
  final dateController = TextEditingController();
  final timeController = TextEditingController();

  final categoryController = Get.put(CategoryController());

  final organizer = Get.find<MyEventController>();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final endDateController = TextEditingController();
  final endTimeController = TextEditingController();
  final vipPrice = TextEditingController();
  final vipCapacity = TextEditingController();
  DateTime? endDate;
  TimeOfDay? endTime;
  String? selectedCategoryId;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  @override
  void dispose() {
    eventController.dispose();
    descriptionController.dispose();
    venueController.dispose();
    ticketController.dispose();
    amountController.dispose();
    dateController.dispose();
    timeController.dispose();
    addressController.dispose();
    cityController.dispose();
    endDateController.dispose();
    endTimeController.dispose();
    vipPrice.dispose();
    vipCapacity.dispose();
    super.dispose();
  }

  Future<void> selectDate({bool end = false}) async {
    final date = await showDatePicker(
      context: context,
      initialDate: (end ? endDate ?? selectedDate : selectedDate) ?? DateTime.now(),
      firstDate: DateTime(1910),
      lastDate: DateTime(3000),
    );

    if (date == null || !mounted) return;

    if (end) {
      endDate = date;
    } else {
      selectedDate = date;
    }
    (end ? endDateController : dateController).text = '${date.day} ${date.month} ${date.year}';
  }

  Future<void> selectTime({bool end = false}) async {
    final time = await showTimePicker(
      context: context,
      initialTime: (end ? endTime : selectedTime) ?? TimeOfDay.now(),
    );

    if (time == null || !mounted) return;

    if (end) {
      endTime = time;
    } else {
      selectedTime = time;
    }
    (end ? endTimeController : timeController).text = time.format(context);
  }

  Future<void> saveEvent() async {
    if (organizer.saving.value) return;
    final title = eventController.text.trim();
    final venue = venueController.text.trim();
    final description = descriptionController.text.trim();
    final address = addressController.text.trim();
    final city = cityController.text.trim();
    if (title.isEmpty || venue.isEmpty || description.isEmpty ||
        address.isEmpty || city.isEmpty || selectedCategoryId == null) {
      Get.snackbar('Event details', 'Enter the event details and select a category.');
      return;
    }
    if (selectedDate == null || selectedTime == null || endDate == null || endTime == null) {
      Get.snackbar('Schedule', 'Select both start and end dates and times.');
      return;
    }
    final start = pakistanTime(selectedDate!, selectedTime!);
    final end = pakistanTime(endDate!, endTime!);
    if (!start.isAfter(DateTime.now()) || !end.isAfter(start)) {
      Get.snackbar('Schedule', 'Choose a future start and an end after the start.');
      return;
    }
    final tickets = <Map<String, dynamic>>[];
    final general = ticket('General', amountController, ticketController);
    if (general == null) return;
    tickets.add(general);
    if (vipPrice.text.trim().isNotEmpty || vipCapacity.text.trim().isNotEmpty) {
      final vip = ticket('VIP', vipPrice, vipCapacity);
      if (vip == null) return;
      tickets.add(vip);
    }
    final ok = await organizer.submit(ApiConstants.creatingDraft, data: {
      'title': title, 'description': description, 'categoryId': selectedCategoryId,
      'venueName': venue, 'address': address, 'city': city,
      'startsAt': start.toIso8601String(), 'endsAt': end.toIso8601String(),
      'timezone': 'Asia/Karachi', 'currency': 'PKR', 'ticketTypes': tickets,
    });
    if (ok && mounted) Navigator.pop(context, true);
  }

  // The form uses Pakistan time (UTC+05:00), even on a device set to another timezone.
  DateTime pakistanTime(DateTime date, TimeOfDay time) {
    return DateTime.utc(date.year, date.month, date.day, time.hour, time.minute)
        .subtract(const Duration(hours: 5));
  }

  Map<String, dynamic>? ticket(String name, TextEditingController priceField,
      TextEditingController capacityField) {
    final price = double.tryParse(priceField.text.trim());
    final capacity = int.tryParse(capacityField.text.trim());
    if (price == null || !price.isFinite || price < 0.01 || capacity == null || capacity < 1) {
      Get.snackbar('Ticket details', 'Enter a positive price and capacity for $name.');
      return null;
    }
    return {'name': name, 'price': price.toStringAsFixed(2), 'capacity': capacity};
  }

  InputDecoration fieldDecoration({
    String? hint,
    IconData? icon,
    double radius = 14,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: AppColors.border),
    );

    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.surface,
      suffixIcon: icon == null ? null : Icon(icon),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = GoogleFonts.dmSans(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.primary,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              Center(
                child: Text(
                  'Create Event',
                  style: GoogleFonts.dmSans(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              Text('Event', style: labelStyle),
              const SizedBox(height: 10),
              TextField(
                controller: eventController,
                decoration: fieldDecoration(
                  hint: 'e.g Future Tech Summit 2026',
                ),
              ),

              const SizedBox(height: 15),

              Text('Category', style: labelStyle),
              const SizedBox(height: 10),

              Obx(() {
                if (categoryController.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final categories = categoryController.categories;
                if (categories.isEmpty) {
                  return TextButton(onPressed: categoryController.getCategories,
                    child: const Text('Reload categories'));
                }

                return DropdownButtonFormField<String>(
                  value: selectedCategoryId,
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(15),
                  hint: const Text('Select Category'),
                  decoration: fieldDecoration(),
                  items: categories.map((category) {
                    return DropdownMenuItem<String>(
                      value: category['id']!,
                      child: Text(category['name']!),
                    );
                  }).toList(),
                  onChanged: (id) {
                    setState(() {
                      selectedCategoryId = id;
                    });
                  },
                );
              }),

              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Start date', style: labelStyle),
                        const SizedBox(height: 8),
                        TextField(
                          controller: dateController,
                          readOnly: true,
                          onTap: selectDate,
                          decoration: fieldDecoration(
                            hint: 'Select Date',
                            icon: Icons.calendar_month,
                            radius: 30,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Start time (PKT)', style: labelStyle),
                        const SizedBox(height: 8),
                        TextField(
                          controller: timeController,
                          readOnly: true,
                          onTap: selectTime,
                          decoration: fieldDecoration(
                            hint: 'Select Time',
                            icon: Icons.access_time,
                            radius: 30,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('End date', style: labelStyle),
                        const SizedBox(height: 8),
                        TextField(
                          controller: endDateController,
                          readOnly: true,
                          onTap: () => selectDate(end: true),
                          decoration: fieldDecoration(
                            hint: 'Select Date',
                            icon: Icons.calendar_month,
                            radius: 30,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('End time (PKT)', style: labelStyle),
                        const SizedBox(height: 8),
                        TextField(
                          controller: endTimeController,
                          readOnly: true,
                          onTap: () => selectTime(end: true),
                          decoration: fieldDecoration(
                            hint: 'Select Time',
                            icon: Icons.access_time,
                            radius: 30,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Text('Venue', style: labelStyle),
              const SizedBox(height: 10),
              TextField(
                controller: venueController,
                decoration: fieldDecoration(hint: 'e.g Expo Hall A'),
              ),

              const SizedBox(height: 15),

              TextField(controller: addressController, decoration: fieldDecoration(hint: 'Address')),
              const SizedBox(height: 15),
              TextField(controller: cityController, decoration: fieldDecoration(hint: 'City')),
              const SizedBox(height: 15),
              Text('Description', style: labelStyle),
              const SizedBox(height: 10),
              TextField(
                controller: descriptionController,
                minLines: 2,
                maxLines: 6,
                decoration: fieldDecoration(hint: 'Enter Description'),
              ),

              const SizedBox(height: 15),

              Row(
                children: [
                  Text('General tickets', style: labelStyle),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: ticketController,
                      keyboardType: TextInputType.number,
                      decoration: fieldDecoration(hint: '100'),
                    ),
                  ),

                  const SizedBox(width: 15),

                  Text('Amount', style: labelStyle),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: fieldDecoration(hint: 'Rs 2500'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text('VIP tickets (optional)', style: labelStyle),
              TextField(controller: vipCapacity, keyboardType: TextInputType.number,
                decoration: fieldDecoration(hint: 'VIP capacity')),
              const SizedBox(height: 8),
              TextField(controller: vipPrice, keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: fieldDecoration(hint: 'VIP price in Rs')),
            ],
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    child: const Text('Cancel'),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: SizedBox(
                  height: 40,
                  child: Obx(() => ElevatedButton(
                    onPressed: organizer.saving.value ? null : saveEvent,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue,
                    ),
                    child: Text(
                      organizer.saving.value ? 'Saving...' : 'Save draft',
                      style: TextStyle(color: AppColors.border),
                    ),
                  )),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}