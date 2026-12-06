import 'dart:convert';

import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/constants/colors.dart';
import 'package:eventhub/constants/images.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:eventhub/views/eventDetails.dart';
import 'package:eventhub/views/notification.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Eventmodel> events = [];
  bool loadingEvents = true;
  bool eventError = false;
  bool expanded = false;
  int request = 0;
  int page = 1;
  bool more = false;

  @override
  void initState() {
    super.initState();
    loadEvents();
  }

  Future<List<Map<String, dynamic>>> fetch(Uri url) async {
    final response = await http.get(url, headers: {
      'Accept': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    }).timeout(const Duration(seconds: 15));
    final json = jsonDecode(response.body);
    if (response.statusCode != 200 || json['success'] != true) {
      throw Exception('Request failed');
    }
    return List<Map<String, dynamic>>.from(json['data']);
  }

  Future<void> loadEvents({int nextPage = 1}) async {
    final current = ++request;
    setState(() => loadingEvents = true);
    try {
      final uri = Uri.parse(ApiConstants.events).replace(queryParameters: {
        'page': '$nextPage',
        'limit': '20',
      });
      final rows = await fetch(uri);
      final loaded = rows.map(Eventmodel.fromJson).toList();
      if (!mounted || current != request) return;
      setState(() {
        events = [...(nextPage == 1 ? <Eventmodel>[] : events), ...loaded];
        page = nextPage;
        more = rows.length == 20;
        eventError = false;
      });
    } catch (_) {
      if (mounted && current == request) setState(() => eventError = true);
    } finally {
      if (mounted && current == request) setState(() => loadingEvents = false);
    }
  }

  void openEvent(Eventmodel event) {
    Get.to(() => EventDetails(event: event));
  }

  Widget photo(Eventmodel event) {
    final url = event.imageUrl;
    Widget fallback() => Image.asset(Images.eventImage, fit: BoxFit.cover);
    if (url == null || url.isEmpty) return fallback();
    return Image.network(url, fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback());
  }

  @override
  Widget build(BuildContext context) {
    

    final banner = events.isEmpty ? null : events.first;
    String date(Eventmodel e) => e.startsAt == null ? '' :
        MaterialLocalizations.of(context).formatMediumDate(e.startsAt!.toLocal());
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: const Icon(Icons.menu, color: AppColors.primary),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.hexagon_outlined, color: AppColors.primary, size: 22),
            SizedBox(width: 6),
            Text(
              'Event ',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Hub',
              style: TextStyle(
                color: AppColors.success,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
       actions: [
  Padding(
    padding: const EdgeInsets.only(right: 8),
    child: IconButton(
      tooltip: 'Notifications',
      icon: const Icon(
        Icons.notifications_none_outlined,
        color: AppColors.primary,
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const NotificationsScreen(),
          ),
        );
      },
    ),
  ),
],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
          child: Column(
            children: [
              if (banner != null)
                GestureDetector(
                  onTap: () => openEvent(banner),
                  child: Container(
                width: double.infinity,
                height: 214,
                padding: const EdgeInsets.all(16),
                alignment: Alignment.bottomCenter,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(38),
                  image: const DecorationImage(
                    image: AssetImage(Images.eventImage),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          banner.event, maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          banner.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppColors.white, fontSize: 12),
                        ),
                        SizedBox(height: 6),
                        Text(
                          [date(banner), banner.venue].where((v) => v.isNotEmpty).join('\n'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )),
                    const CircleAvatar(
                      radius: 19,
                      backgroundColor: AppColors.sage,
                      child: Icon(
                        Icons.arrow_forward,
                        size: 17,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 14),
              Row(children: [
                const Expanded(child: Text('Featured Events', style: TextStyle(
                    color: AppColors.primary, fontSize: 15, fontWeight: FontWeight.bold))),
                if (!expanded && events.length > 3)
                  TextButton(onPressed: () => setState(() => expanded = true), child: const Text('See All')),
              ]),
              const SizedBox(height: 8),
              if (loadingEvents) const CircularProgressIndicator()
              else if (eventError) TextButton(onPressed: () => loadEvents(), child: const Text('Retry events'))
              else if (events.isEmpty) const Text('No events available yet.'),
              for (final event in (expanded ? events : events.take(3)))
                GestureDetector(onTap: () => openEvent(event), child:
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.black05,
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      ClipRRect(borderRadius: BorderRadius.circular(22),
                        child: SizedBox(width: 76, height: 96, child: photo(event))),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Text(
                                event.event,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  color: AppColors.mutedText,
                                  size: 13,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    date(event),
                                    style: const TextStyle(
                                      color: AppColors.mutedText,
                                      fontSize: 12,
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
                                  color: AppColors.mutedText,
                                  size: 13,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    event.venue,
                                    style: const TextStyle(
                                      color: AppColors.mutedText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  event.displayPrice,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Icon(
                                  Icons.favorite_border,
                                  color: AppColors.mutedText,
                                  size: 18,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
              if (expanded && more && !loadingEvents && !eventError)
                TextButton(onPressed: () => loadEvents(nextPage: page + 1), child: const Text('Load more')),
            ],
          ),
        ),
      ),
    );
  }
}