import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String bookingId;
  final String userId;
  final String userName;
  final String userPhone;
  final String providerId;
  final String providerName;
  final String serviceCategory;
  final String description;
  final double priceMin;
  final double priceMax;
  final List<String> photos;
  final DateTime bookingDate;
  final String timeSlot;
  final String status;
  final double userRating;
  final String userReview;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BookingModel({
    required this.bookingId,
    required this.userId,
    required this.userName,
    this.userPhone = '',
    required this.providerId,
    required this.providerName,
    required this.serviceCategory,
    this.description = '',
    this.priceMin = 0.0,
    this.priceMax = 0.0,
    this.photos = const [],
    required this.bookingDate,
    this.timeSlot = '',
    this.status = 'pending',
    this.userRating = 0,
    this.userReview = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      bookingId: map['bookingId'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userPhone: map['userPhone'] ?? '',
      providerId: map['providerId'] ?? '',
      providerName: map['providerName'] ?? '',
      serviceCategory: map['serviceCategory'] ?? '',
      description: map['description'] ?? '',
      priceMin: (map['priceMin'] ?? 0).toDouble(),
      priceMax: (map['priceMax'] ?? 0).toDouble(),
      photos: List<String>.from(map['photos'] ?? []),
      bookingDate:
          (map['bookingDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      timeSlot: map['timeSlot'] ?? '',
      status: map['status'] ?? 'pending',
      userRating: (map['userRating'] ?? 0).toDouble(),
      userReview: map['userReview'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'providerId': providerId,
      'providerName': providerName,
      'serviceCategory': serviceCategory,
      'description': description,
      'priceMin': priceMin,
      'priceMax': priceMax,
      'photos': photos,
      'bookingDate': Timestamp.fromDate(bookingDate),
      'timeSlot': timeSlot,
      'status': status,
      'userRating': userRating,
      'userReview': userReview,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  BookingModel copyWith({
    String? bookingId,
    String? userId,
    String? userName,
    String? userPhone,
    String? providerId,
    String? providerName,
    String? serviceCategory,
    String? description,
    double? priceMin,
    double? priceMax,
    List<String>? photos,
    DateTime? bookingDate,
    String? timeSlot,
    String? status,
    double? userRating,
    String? userReview,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookingModel(
      bookingId: bookingId ?? this.bookingId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userPhone: userPhone ?? this.userPhone,
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      serviceCategory: serviceCategory ?? this.serviceCategory,
      description: description ?? this.description,
      priceMin: priceMin ?? this.priceMin,
      priceMax: priceMax ?? this.priceMax,
      photos: photos ?? this.photos,
      bookingDate: bookingDate ?? this.bookingDate,
      timeSlot: timeSlot ?? this.timeSlot,
      status: status ?? this.status,
      userRating: userRating ?? this.userRating,
      userReview: userReview ?? this.userReview,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
