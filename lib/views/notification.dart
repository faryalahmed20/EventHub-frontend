import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/constants/colors.dart';
import 'package:eventhub/controller/bookingApi.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<String> messages = [];

  int nextPage = 1;
  bool isLoading = false;
  bool hasMore = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    if (isLoading || !hasMore) return;

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    const limit = 20;
    final url = '${ApiConstants.notifications}?page=$nextPage&limit=$limit';
    final data = await BookingApi.request(url);

    if (!mounted) return;

    // BookingApi.request() response ke andar wala "data" return karta hai.
    final rows = data is Map ? (data['items'] ?? data['notifications']) : data;

    if (rows is! List) {
      setState(() {
        isLoading = false;
        errorMessage = data == null
            ? 'Could not load notifications.'
            : 'Could not read the notification list.';
      });
      return;
    }

    final newMessages = <String>[];

    for (final row in rows) {
      if (row is Map) {
        for (final key in ['message', 'body', 'title']) {
          final value = row[key];
          if (value is String && value.trim().isNotEmpty) {
            newMessages.add(value.trim());
            break;
          }
        }
      }
    }

    setState(() {
      isLoading = false;

      if (newMessages.length != rows.length) {
        errorMessage = 'Could not read the notification text.';
        return;
      }

      messages.addAll(newMessages);
      nextPage++;
      hasMore = rows.length == limit;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          'Notifications',
          style: GoogleFonts.sora(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          children: [
            for (final message in messages)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 5,
                ),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  message,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: AppColors.primary,
                  ),
                ),
              ),

            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (errorMessage.isNotEmpty)
              Column(
                children: [
                  Text(errorMessage),
                  TextButton(
                    onPressed: loadNotifications,
                    child: const Text('Retry'),
                  ),
                ],
              )
            else if (messages.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('No notifications yet.')),
              )
            else if (hasMore)
              TextButton(
                onPressed: loadNotifications,
                child: const Text('Load more'),
              ),
          ],
        ),
      ),
    );
  }
}