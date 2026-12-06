import 'dart:async';
import 'dart:convert';
import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/constants/colors.dart';
import 'package:eventhub/constants/images.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:eventhub/views/bookTickets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class EventDetails extends StatefulWidget {
  final Eventmodel? event;
  const EventDetails({super.key, this.event});

  @override
  State<EventDetails> createState() => _EventDetailsState();
}

class _EventDetailsState extends State<EventDetails> {
  late Future<Eventmodel> details;

  @override
  void initState() {
    super.initState();
    details = loadDetails();
  }

  Future<Eventmodel> loadDetails() async {
    final selected = widget.event;
    if (selected == null) {
      throw const FormatException('Open an event from Explore.');
    }
    final id = selected.id;
    if (id == null) return selected; 

    final url = Uri.parse('${ApiConstants.events}/${Uri.encodeComponent(id)}');
    final response = await http
        .get(
          url,
          headers: {
            'Accept': 'application/json',
            'ngrok-skip-browser-warning': 'true',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 404) {
      throw const FormatException('This published event is unavailable.');
    }
    if (response.statusCode != 200) {
      throw FormatException('Could not load event (${response.statusCode}).');
    }

    final result = jsonDecode(response.body);
    if (result is! Map ||
        result['success'] != true ||
        result['data'] is! Map<String, dynamic>) {
      throw const FormatException('Unexpected event response.');
    }
    return Eventmodel.fromJson(result['data'] as Map<String, dynamic>);
  }

  String dateLabel(DateTime? start) {
    if (start == null) return 'Date unavailable';
    final local = start.toLocal();
    final day = MaterialLocalizations.of(context).formatMediumDate(local);
    final time = TimeOfDay.fromDateTime(local).format(context);
    return '$day • $time (local time)';
  }

  Widget info(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.mutedText),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: const TextStyle(color: AppColors.mutedText)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FutureBuilder<Eventmodel>(
          future: details,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final error = snapshot.error;
              final message = error is FormatException
                  ? error.message
                  : 'Could not load event details. Please try again.';
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message, textAlign: TextAlign.center),
                    if (widget.event != null)
                      TextButton(
                        onPressed: () => setState(() {
                          details = loadDetails();
                        }),
                        child: const Text('Try again'),
                      ),
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Back'),
                    ),
                  ],
                ),
              );
            }

            final event = snapshot.requireData;
            final imageUrl = event.imageUrl;
            final available = event.availableQuantity;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 250,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(Images.eventImage, fit: BoxFit.cover),
                              if (imageUrl != null && imageUrl.isNotEmpty)
                                Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const SizedBox.shrink(),
                                ),
                              Positioned(
                                top: 54,
                                left: 18,
                                right: 18,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CircleAvatar(
                                      radius: 19,
                                      backgroundColor: AppColors.black40,
                                      child: BackButton(
                                        color: AppColors.white,
                                        onPressed: () => Get.back(),
                                      ),
                                    ),
                                    const CircleAvatar(
                                      radius: 19,
                                      backgroundColor: AppColors.black40,
                                      child: Icon(
                                        Icons.favorite,
                                        color: AppColors.accentRed,
                                        size: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.sageLight,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  event.category,
                                  style: const TextStyle(
                                    color: AppColors.success,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                event.event,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              info(
                                Icons.calendar_today_outlined,
                                dateLabel(event.startsAt),
                              ),
                              const SizedBox(height: 6),
                              info(Icons.location_on_outlined, event.venue),
                              if (available != null) ...[
                                const SizedBox(height: 6),
                                info(
                                  Icons.confirmation_number_outlined,
                                  '$available tickets available',
                                ),
                              ],
                              const SizedBox(height: 20),
                              const Text(
                                'About this event',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                event.description,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.mutedText,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'From',
                              style: TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              event.displayPrice,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: available == 0
                              ? null
                              : () => Get.to(
                                  () => BookTickets(event: event),
                                  arguments: event.id,
                                ),
                          child: const Text('Book Tickets'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
