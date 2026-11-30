import 'package:get/get.dart';

class Eventmodel {
  final String event;
  final String category;
  final String venue;
  final String description;
  final int totalTickets;
  final double ticketPrice;

  const Eventmodel({
    required this.event,
    required this.category,
    required this.venue,
    required this.description,
    required this.totalTickets,
    required this.ticketPrice,
  });
  factory Eventmodel.fromJson(Map<String, dynamic> json) {
    final category = json['category'] as Map<String, dynamic>;

    return Eventmodel(
      event: json['title'] as String,
      category: category['name'] as String,
      venue: '${json['venueName']}, ${json['city']}',
      description: json['description'] as String,
      totalTickets: (json['totalCapacity'] as num).toInt(),
      ticketPrice: double.parse(json['startingPrice'].toString()),
    );
  }
}

class MyEventController extends GetxController {
  final RxList<Eventmodel> events = <Eventmodel>[].obs;
  void addEvents(Eventmodel event) {
    events.insert(0, event);
    update();
  }
}
