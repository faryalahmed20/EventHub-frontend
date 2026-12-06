import 'eventActions.dart';
import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/constants/colors.dart';
import 'package:eventhub/constants/images.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:eventhub/views/createEvent.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Organizerseventscreen extends StatefulWidget {
  const Organizerseventscreen({super.key});

  @override
  State<Organizerseventscreen> createState() => _OrganizerseventscreenState();
}

class _OrganizerseventscreenState extends State<Organizerseventscreen> {
  final controller = Get.put(MyEventController());

  Future<void> openForm() async {
    final created = await showModalBottomSheet<bool>(
      context: context, isScrollControlled: true,
      builder: (_) => const Createevent(),
    );
    if (created == true) {
      Get.snackbar('Success', 'Draft created.');
      await controller.getEvents();
    }
  }

  Future<void> publish(String id) async {
    final ok = await controller.submit(ApiConstants.publishOrganizerEvent(id));
    if (ok) {
      Get.snackbar('Success', 'Event published.');
      await controller.getEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Events'), centerTitle: true,
        backgroundColor: AppColors.blue, foregroundColor: AppColors.border,
        actions: [IconButton(icon: const Icon(Icons.refresh),
          onPressed: controller.getEvents, tooltip: 'Refresh events')],
      ),
      body: Obx(() {
        if (controller.loading.value) return const Center(child: CircularProgressIndicator());
        if (controller.events.isEmpty) return const Center(child: Text('No events to show'));
        final busy = controller.saving.value;
        return ListView.builder(
          padding: const EdgeInsets.all(16), itemCount: controller.events.length,
          itemBuilder: (_, index) {
            final item = controller.events[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.surface,
                borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(20),
                  child: Image.asset(Images.eventImage, width: 76, height: 90, fit: BoxFit.cover)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.event, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  if (item.venue.isNotEmpty) Text(item.venue),
                  Text(item.hasPrice ? 'Ticket price from ${item.displayPrice}' : item.displayPrice),
                  if (item.hasCapacity) Text('Total tickets: ${item.totalTickets}'),
                  Text(item.status),
                  if (item.id != null)
                    EventActions(key: ValueKey(item.id), event: item, controller: controller),
                  if (item.status == 'DRAFT' && item.id != null)
                    TextButton(onPressed: busy ? null : () => publish(item.id!), child: const Text('Publish')),
                ])),
              ]),
            );
          },
        );
      }),
      bottomNavigationBar: SafeArea(minimum: const EdgeInsets.all(16),
        child: Obx(() => ElevatedButton.icon(
          onPressed: controller.loading.value || controller.saving.value ? null : openForm,
          icon: const Icon(Icons.add), label: const Text('Create event'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
        ))),
    );
  }
}
