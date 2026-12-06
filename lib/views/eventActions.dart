import 'dart:convert';
import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class EventActions extends StatefulWidget {
  final Eventmodel event;
  final MyEventController controller;
  const EventActions({super.key, required this.event, required this.controller});

  @override
  State<EventActions> createState() => _EventActionsState();
}

class _EventActionsState extends State<EventActions> {
  String get url => '${ApiConstants.creatingDraft}/${widget.event.id}';
  Map<String, dynamic> stats = {};
  bool loadingStats = true;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    loadStats();
  }

  Future<http.Response?> request(String method, String path, [Map? body]) async {
    try {
      final headers = await widget.controller.headers();
      if (headers == null) return null;
      final uri = Uri.parse(path);
      late Future<http.Response> call;
      switch (method) {
        case 'PATCH':
          call = http.patch(uri, headers: headers, body: jsonEncode(body));
          break;
        case 'DELETE':
          call = http.delete(uri, headers: headers);
          break;
        case 'POST':
          call = http.post(uri, headers: headers);
          break;
        default:
          call = http.get(uri, headers: headers);
      }
      final response = await call.timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) return response;
      final error = jsonDecode(response.body)['error'];
      Get.snackbar('Event', error?['message'] ?? 'Request failed.');
    } catch (_) {
      Get.snackbar('Event', 'Could not confirm the result. Refresh and check your connection.');
    }
    return null;
  }

  Future<Map<String, dynamic>?> read(String path) async {
    final response = await request('GET', path);
    if (response == null) return null;
    try {
      final data = jsonDecode(response.body)['data'];
      if (data is Map<String, dynamic>) return data;
    } catch (_) {
      // Fall through to the same message for an unreadable response.
    }
    Get.snackbar('Event', 'Unexpected event response.');
    return null;
  }

  Future<void> loadStats() async {
    final data = await read('$url/stats');
    if (mounted) setState(() {
      stats = data ?? {};
      loadingStats = false;
    });
  }

  Future<void> change(String method, String path, [Map? body]) async {
    final result = await request(method, path, body);
    if (result == null) return;
    Get.snackbar('Success', 'Event updated.');
    await widget.controller.getEvents();
  }

  Future<bool> confirm(String action, String target) async {
    return await showDialog<bool>(context: context, builder: (dialog) => AlertDialog(
      title: Text('$action?'), content: Text(target),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Go back')),
        TextButton(onPressed: () => Navigator.pop(dialog, true), child: Text(action)),
      ],
    )) ?? false;
  }

  Future<Map<String, String>?> editFields(String title, Map<String, String> initial) {
    final values = Map<String, String>.from(initial);
    return showDialog<Map<String, String>>(context: context, builder: (dialog) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min,
        children: initial.entries.map((entry) => TextFormField(
          initialValue: entry.value, decoration: InputDecoration(labelText: entry.key),
          onChanged: (value) => values[entry.key] = value.trim(),
        )).toList())),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Cancel')),
        TextButton(onPressed: () {
          if (values.values.any((value) => value.isEmpty)) {
            Get.snackbar('Details', 'Please fill all fields.');
            return;
          }
          Navigator.pop(dialog, values);
        }, child: const Text('Save')),
      ],
    ));
  }

  Future<void> manageTickets(String action) async {
    final data = await read(url);
    if (!mounted || data == null) return;
    final types = data['ticketTypes'];
    if (types is! List || types.isEmpty) {
      Get.snackbar('Tickets', 'No ticket types available.');
      return;
    }
    final ticket = await showDialog<Map>(context: context, builder: (dialog) => SimpleDialog(
      title: Text('$action — choose ticket type'),
      children: types.whereType<Map>().where((t) => t['id'] is String).map((t) =>
        SimpleDialogOption(onPressed: () => Navigator.pop(dialog, t),
          child: Text('${t['name']} · ${t['price']} PKR · capacity ${t['capacity']}'))).toList(),
    ));
    if (!mounted || ticket == null) return;
    final path = '$url/ticket-types/${ticket['id']}';
    if (action == 'Delete ticket type') {
      if (await confirm(action, '${ticket['name']} — ${widget.event.event}')) {
        await change('DELETE', path);
      }
      return;
    }
    final values = await editFields(action, {
      'Price': '${ticket['price']}', 'Capacity': '${ticket['capacity']}',
    });
    if (values == null) return;
    final price = double.tryParse(values['Price']!);
    final capacity = int.tryParse(values['Capacity']!);
    if (price == null || !price.isFinite || price < 0 || capacity == null || capacity < 1) {
      Get.snackbar('Tickets', 'Enter a valid price and positive whole capacity.');
      return;
    }
    await change('PATCH', path, {'price': price.toStringAsFixed(2), 'capacity': capacity});
  }

  Future<void> handle(String action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (action == 'Edit event') {
        final data = await read(url);
        if (data == null || !mounted) return;
        final values = await editFields(action, {
          'Title': data['title'] ?? '', 'Venue': data['venueName'] ?? '',
        });
        if (values != null) await change('PATCH', url, {'title': values['Title'], 'venueName': values['Venue']});
      } else if (action == 'Delete draft' || action == 'Cancel event') {
        if (await confirm(action, widget.event.event)) {
          if (action == 'Delete draft') {
            await change('DELETE', url);
          } else {
            await change('POST', '$url/cancel');
          }
        }
      } else {
        await manageTickets(action);
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final future = event.startsAt?.isAfter(DateTime.now()) ?? true;
    final active = event.status != 'CANCELLED' && future;
    final actions = [
      if (active) 'Edit event',
      if (active) 'Edit ticket type',
      if (active) 'Delete ticket type',
      if (event.status == 'DRAFT') 'Delete draft',
      if (event.status == 'PUBLISHED' && future) 'Cancel event',
    ];
    final sold = stats['ticketsSold'] ?? stats['soldQuantity'];
    final available = stats['availableQuantity'] ?? stats['ticketsRemaining'] ?? event.availableQuantity;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (loadingStats) const Text('Loading ticket counts…')
      else Text('Sold: ${sold ?? "Unavailable"}   •   Available: ${available ?? "Unavailable"}'),
      if (actions.isNotEmpty) PopupMenuButton<String>(
        enabled: !busy, onSelected: handle,
        itemBuilder: (_) => actions.map((action) =>
          PopupMenuItem(value: action, child: Text(action))).toList(),
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(busy ? 'Updating…' : 'Manage event ▾')),
      ),
    ]);
  }
}
