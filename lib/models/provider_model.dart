import 'package:cloud_firestore/cloud_firestore.dart';
import 'time_slot_model.dart';

class ProviderModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String whatsappNumber;
  final String photoUrl;
  final String serviceCategory;
  final List<String> subServices;
  final int experience;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final double latitude;
  final double longitude;
  final double serviceRadius;
  final bool isAvailable;
  final Map<String, TimeSlotModel> availableSlots;
  final double priceMin;
  final double priceMax;
  final double rating;
  final int totalReviews;
  final int totalBookings;
  final bool isVerified;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProviderModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone = '',
    this.whatsappNumber = '',
    this.photoUrl = '',
    required this.serviceCategory,
    this.subServices = const [],
    this.experience = 0,
    this.address = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.serviceRadius = 10.0,
    this.isAvailable = true,
    this.availableSlots = const {},
    this.priceMin = 0,
    this.priceMax = 0,
    this.rating = 0.0,
    this.totalReviews = 0,
    this.totalBookings = 0,
    this.isVerified = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProviderModel.fromMap(Map<String, dynamic> map) {
    // Parse available slots
    Map<String, TimeSlotModel> slots = {};
    if (map['availableSlots'] != null) {
      (map['availableSlots'] as Map<String, dynamic>).forEach((key, value) {
        slots[key] = TimeSlotModel.fromMap(Map<String, dynamic>.from(value));
      });
    }

    return ProviderModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      whatsappNumber: map['whatsappNumber'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      serviceCategory: map['serviceCategory'] ?? '',
      subServices: List<String>.from(map['subServices'] ?? []),
      experience: (map['experience'] ?? 0).toInt(),
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      pincode: map['pincode'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      serviceRadius: (map['serviceRadius'] ?? 10.0).toDouble(),
      isAvailable: map['isAvailable'] ?? true,
      availableSlots: slots,
      priceMin: (map['priceRange']?['min'] ?? 0).toDouble(),
      priceMax: (map['priceRange']?['max'] ?? 0).toDouble(),
      rating: (map['rating'] ?? 0.0).toDouble(),
      totalReviews: (map['totalReviews'] ?? 0).toInt(),
      totalBookings: (map['totalBookings'] ?? 0).toInt(),
      isVerified: map['isVerified'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    Map<String, dynamic> slotsMap = {};
    availableSlots.forEach((key, value) {
      slotsMap[key] = value.toMap();
    });

    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'whatsappNumber': whatsappNumber,
      'photoUrl': photoUrl,
      'serviceCategory': serviceCategory,
      'subServices': subServices,
      'experience': experience,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'latitude': latitude,
      'longitude': longitude,
      'serviceRadius': serviceRadius,
      'isAvailable': isAvailable,
      'availableSlots': slotsMap,
      'priceRange': {'min': priceMin, 'max': priceMax},
      'rating': rating,
      'totalReviews': totalReviews,
      'totalBookings': totalBookings,
      'isVerified': isVerified,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  ProviderModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? whatsappNumber,
    String? photoUrl,
    String? serviceCategory,
    List<String>? subServices,
    int? experience,
    String? address,
    String? city,
    String? state,
    String? pincode,
    double? latitude,
    double? longitude,
    double? serviceRadius,
    bool? isAvailable,
    Map<String, TimeSlotModel>? availableSlots,
    double? priceMin,
    double? priceMax,
    double? rating,
    int? totalReviews,
    int? totalBookings,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProviderModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      serviceCategory: serviceCategory ?? this.serviceCategory,
      subServices: subServices ?? this.subServices,
      experience: experience ?? this.experience,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      serviceRadius: serviceRadius ?? this.serviceRadius,
      isAvailable: isAvailable ?? this.isAvailable,
      availableSlots: availableSlots ?? this.availableSlots,
      priceMin: priceMin ?? this.priceMin,
      priceMax: priceMax ?? this.priceMax,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      totalBookings: totalBookings ?? this.totalBookings,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
