import 'dart:convert';

import 'package:eventhub/constants/api_constants.dart';
import 'package:http/http.dart' as http;
import 'package:eventhub/constants/colors.dart';
import 'package:eventhub/constants/images.dart';
import 'package:eventhub/controller/exploreController.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:eventhub/views/eventDetails.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExploreEvents extends StatefulWidget {
  const ExploreEvents({super.key});

  @override
  State<ExploreEvents> createState() => _ExploreEventsState();
}

class _ExploreEventsState extends State<ExploreEvents> {
  final search = TextEditingController();
  String query = '';
  String selected = 'all';
  List<String> categoryNames = const [
    'Arts', 'Business', 'Music', 'Sports', 'Tech', 'Workshops',
  ];

  String categoryKey(String name) {
    final key = name.trim().toLowerCase();
    if (key == 'tech event') return 'tech';
    if (key == 'workshop') return 'workshops';
    return key;
  }

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.categories),
        headers: {'ngrok-skip-browser-warning': 'true'},
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return;
      final body = jsonDecode(response.body);
      if (body is! Map || body['data'] is! List) return;
      final names = (body['data'] as List).whereType<Map>()
          .map((row) => row['name']).whereType<String>().toList();
      if (mounted) setState(() => categoryNames = [...categoryNames, ...names]);
    } catch (error) {
      debugPrint('Explore categories: $error');
    }
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }


  final MyEventController controller = Get.put(MyEventController());
  final ExploreController exploreController = Get.put(ExploreController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        leading: const BackButton(),
        title: const Text(
          'Explore Events',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Icon(Icons.tune, size: 20),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SizedBox(
                  height: 42,
                  child: TextField(
                    controller: search,
                    onChanged: (value) => setState(() => query = value),
                    textAlignVertical: TextAlignVertical.center,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search events',
                      isDense: true,
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      prefixIcon: const Icon(Icons.search, size: 19),
                      suffixIcon: query.isEmpty ? null : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          search.clear();
                          setState(() => query = '');
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Obx(() {
                final labels = <String, String>{'all': 'All'};
                for (final name in [
                  ...categoryNames,
                  ...exploreController.events.map((event) => event.category),
                  ...controller.events.map((event) => event.category),
                ]) {
                  final key = categoryKey(name);
                  if (key.isNotEmpty) labels.putIfAbsent(key, () => name.trim());
                }
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: labels.entries.map((entry) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(entry.value),
                        selected: selected == entry.key,
                        onSelected: (_) => setState(() => selected = entry.key),
                      ),
                    )).toList(),
                  ),
                );
              }),
              const SizedBox(height: 14),
              Expanded(
                child: Obx(() {
                  if (exploreController.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final error = exploreController.errorMessage.value;

                  if (error.isNotEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(error, textAlign: TextAlign.center),
                          TextButton(
                            onPressed: exploreController.fetchEvents,
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    );
                  }

                  final term = query.trim().toLowerCase();
                  final events = <Eventmodel>[
                    ...exploreController.events,
                    ...controller.events,
                  ].where((item) {
                    final category = categoryKey(item.category);
                    if (selected != 'all' && selected != category) return false;
                    return [item.event, item.category, category, item.venue]
                        .any((field) => field.toLowerCase().contains(term));
                  }).toList();

                  if (events.isEmpty) {
                    return const Center(
                      child: Text('No events found'),
                    );
                  }

                  return ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final item = events[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(30),
                          onTap: () {
                            Get.to(() => EventDetails(event: item));
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 76,
                                  height: 96,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(22),
                                    image: const DecorationImage(
                                      image: AssetImage(
                                        Images.eventImage,
                                      ),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Center(
                                        child: Text(
                                          item.event,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.category_outlined,
                                            size: 13,
                                            color: AppColors.mutedText,
                                          ),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              item.category,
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
                                              item.venue,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.mutedText,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.displayPrice,
                                              style: const TextStyle(
                                                color: AppColors.primary,
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.favorite_border,
                                            size: 18,
                                            color: AppColors.mutedText,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}