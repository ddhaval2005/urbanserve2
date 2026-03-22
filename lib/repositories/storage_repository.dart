import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class StorageRepository {
  final CloudinaryPublic _cloudinary;

  StorageRepository()
      : _cloudinary = CloudinaryPublic(
          dotenv.get('CLOUDINARY_CLOUD_NAME', fallback: ''),
          dotenv.get('CLOUDINARY_UPLOAD_PRESET', fallback: ''),
          cache: false,
        );

  Future<String> uploadProfileImage(String uid, File file) async {
    try {
      CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          file.path,
          folder: 'profile_images',
          publicId: uid,
          resourceType: CloudinaryResourceType.Image,
        ),
      );
      return response.secureUrl;
    } catch (e) {
      throw Exception('Failed to upload profile image to Cloudinary: $e');
    }
  }

  Future<String> uploadBookingImage(
      String bookingId, File file, int index) async {
    try {
      CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          file.path,
          folder: 'booking_images/$bookingId',
          publicId: index.toString(),
          resourceType: CloudinaryResourceType.Image,
        ),
      );
      return response.secureUrl;
    } catch (e) {
      throw Exception('Failed to upload booking image to Cloudinary: $e');
    }
  }

  Future<void> deleteImage(String url) async {
    // Cloudinary standard API requires API Secret for deletion, 
    // which shouldn't be stored on the client side for security.
    // For now, we leave this functionality out or use it for Firebase if still enabled.
  }
}
