class TimeSlotModel {
  final String start;
  final String end;
  final bool isAvailable;

  const TimeSlotModel({
    this.start = '09:00',
    this.end = '18:00',
    this.isAvailable = true,
  });

  factory TimeSlotModel.fromMap(Map<String, dynamic> map) {
    return TimeSlotModel(
      start: map['start'] ?? '09:00',
      end: map['end'] ?? '18:00',
      isAvailable: map['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'start': start,
      'end': end,
      'isAvailable': isAvailable,
    };
  }

  TimeSlotModel copyWith({
    String? start,
    String? end,
    bool? isAvailable,
  }) {
    return TimeSlotModel(
      start: start ?? this.start,
      end: end ?? this.end,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  static Map<String, TimeSlotModel> defaultSlots() {
    return {
      'monday': const TimeSlotModel(),
      'tuesday': const TimeSlotModel(),
      'wednesday': const TimeSlotModel(),
      'thursday': const TimeSlotModel(),
      'friday': const TimeSlotModel(),
      'saturday': const TimeSlotModel(start: '10:00', end: '16:00'),
      'sunday': const TimeSlotModel(isAvailable: false),
    };
  }
}
