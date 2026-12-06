import 'package:eventhub/constants/colors.dart';
import 'package:eventhub/constants/images.dart';
import 'package:eventhub/controller/bookTicketsController.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:eventhub/views/checkOut.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BookTickets extends StatefulWidget {
  final Eventmodel? event;

  const BookTickets({super.key, this.event});

  @override
  State<BookTickets> createState() => _BookTicketsState();
}

class _BookTicketsState extends State<BookTickets> {
  final bookTickets = Bookticketscontroller();
  late final String? eventId;

  @override
  void initState() {
    super.initState();

    final argument = Get.arguments;
    eventId = widget.event?.id ?? (argument is String ? argument : null);
    bookTickets.load(eventId);
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final start = event?.startsAt?.toLocal();
    final currency = event?.currency ?? 'PKR';

    final date = start == null
        ? 'Date unavailable'
        : '${MaterialLocalizations.of(context).formatMediumDate(start)}'
            ' • ${TimeOfDay.fromDateTime(start).format(context)}';

    String money(int minor) {
      final label = currency == 'PKR' ? 'Rs.' : currency;
      return '$label ${(minor / 100).toStringAsFixed(2)}';
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        leading: const BackButton(),
        title: const Text(
          'Book Tickets',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 76,
                              height: 96,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                image: const DecorationImage(
                                  image: AssetImage(Images.eventImage),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    event?.event ?? 'Event tickets',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 13,
                                        color: AppColors.mutedText,
                                      ),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          date,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.mutedText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on_outlined,
                                        size: 14,
                                        color: AppColors.mutedText,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          event?.venue ?? 'Venue unavailable',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.mutedText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Select Tickets',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Obx(() {
                        if (bookTickets.loading.value) {
                          return const CircularProgressIndicator();
                        }

                        if (bookTickets.error.value.isNotEmpty) {
                          return Column(
                            children: [
                              Text(bookTickets.error.value),
                              if (eventId != null)
                                TextButton(
                                  onPressed: () => bookTickets.load(eventId),
                                  child: const Text('Try again'),
                                ),
                            ],
                          );
                        }

                        if (bookTickets.types.isEmpty) {
                          return const Text('No ticket types available.');
                        }

                        return Column(
                          children: [
                            for (final type in bookTickets.types)
                              Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            type.name,
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            money(type.priceMinor),
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontSize: 18,
                                            ),
                                          ),
                                          Text('${type.available} available'),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.remove),
                                      onPressed: bookTickets.quantity(type) > 0
                                          ? () => bookTickets.change(type, -1)
                                          : null,
                                    ),
                                    Text('${bookTickets.quantity(type)}'),
                                    IconButton(
                                      icon: const Icon(Icons.add),
                                      onPressed: bookTickets.quantity(type) <
                                              type.available
                                          ? () => bookTickets.change(type, 1)
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        );
                      }),
                      const SizedBox(height: 22),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Amount',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Obx(
                              () => Text(
                                money(bookTickets.totalMinor),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: Obx(
                  () => ElevatedButton(
                    onPressed: bookTickets.quantities.isEmpty
                        ? null
                        : () async {
                            final reserved = await Get.to(
                              () => const Checkout(),
                              arguments: {
                                'eventId': eventId,
                                'items': [
                                  for (final entry
                                      in bookTickets.quantities.entries)
                                    {
                                      'ticketTypeId': entry.key,
                                      'quantity': entry.value,
                                    },
                                ],
                                'totalMinor': bookTickets.totalMinor,
                                'currency': currency,
                              },
                            );

                            if (reserved == true && mounted) {
                              await bookTickets.load(eventId);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      disabledBackgroundColor: AppColors.primary,
                      disabledForegroundColor: AppColors.onPrimary,
                    ),
                    child: const Text('Review Booking'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}