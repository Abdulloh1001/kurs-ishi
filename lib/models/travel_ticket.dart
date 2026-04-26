class TravelTicket {
  const TravelTicket({
    required this.id,
    required this.title,
    required this.from,
    required this.to,
    required this.date,
    required this.time,
    required this.duration,
    required this.price,
    required this.rating,
    required this.tags,
    this.seatType,
  });

  final String id;
  final String title;
  final String from;
  final String to;
  final String date;
  final String time;
  final String duration;
  final double price;
  final double rating;
  final List<String> tags;
  final String? seatType;

  TravelTicket copyWith({
    String? seatType,
  }) {
    return TravelTicket(
      id: id,
      title: title,
      from: from,
      to: to,
      date: date,
      time: time,
      duration: duration,
      price: price,
      rating: rating,
      tags: tags,
      seatType: seatType ?? this.seatType,
    );
  }
}
