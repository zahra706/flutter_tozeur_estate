// lib/utils/helpers.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Helpers {
  // Format price with thousands separator
  static String formatPrice(double price) {
    final formatter = NumberFormat('#,###', 'fr_FR');
    return '${formatter.format(price)} TND';
  }

  // Format date
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'fr_FR').format(date);
  }

  // Format date with time
  static String formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy à HH:mm', 'fr_FR').format(date);
  }

  // Get relative time (e.g., "il y a 2 heures")
  static String getRelativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return 'il y a $years ${years > 1 ? 'ans' : 'an'}'; // CORRECTION: $years au lieu de $ans
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return 'il y a $months mois';
    } else if (difference.inDays > 0) {
      return 'il y a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'il y a ${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return 'il y a ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      return 'à l\'instant';
    }
  }

  // Validate email
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  // Validate phone number (Tunisian format)
  static bool isValidPhone(String phone) {
    final phoneRegex = RegExp(r'^[259]\d{7}$');
    return phoneRegex.hasMatch(phone.replaceAll(RegExp(r'[\s\-+]'), ''));
  }

  // Show snackbar
  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Show loading dialog
  static void showLoadingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text(message),
          ],
        ),
      ),
    );
  }

  // Hide loading dialog
  static void hideLoadingDialog(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop();
  }

  // Capitalize first letter of each word
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  // Get property type icon
  static IconData getPropertyTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'appartement':
        return Icons.apartment;
      case 'villa':
        return Icons.villa;
      case 'maison':
        return Icons.house;
      case 'terrain':
        return Icons.landscape;
      case 'bureau':
        return Icons.business_center;
      case 'commerce':
        return Icons.store;
      case 'garage':
        return Icons.garage;
      default:
        return Icons.home;
    }
  }

  // Generate placeholder image URL based on property type
  static String getPlaceholderImage(String propertyType) {
    switch (propertyType.toLowerCase()) {
      case 'appartement':
        return 'assets/images/apartment_placeholder.jpg';
      case 'villa':
        return 'assets/images/villa_placeholder.jpg';
      case 'maison':
        return 'assets/images/house_placeholder.jpg';
      case 'terrain':
        return 'assets/images/land_placeholder.jpg';
      case 'bureau':
        return 'assets/images/office_placeholder.jpg';
      case 'commerce':
        return 'assets/images/commerce_placeholder.jpg';
      default:
        return 'assets/images/property_placeholder.jpg';
    }
  }
}

// Extension for String capitalization
extension StringExtensions on String {
  String capitalize() {
    return Helpers.capitalize(this);
  }
}

// Extension for DateTime formatting
extension DateTimeExtensions on DateTime {
  String get relativeTime => Helpers.getRelativeTime(this);
  String get formattedDate => Helpers.formatDate(this);
  String get formattedDateTime => Helpers.formatDateTime(this);
}