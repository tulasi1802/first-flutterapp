import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Save booking document to 'bookings' collection in Firestore
  Future<void> saveBooking({
    required Map<String, dynamic> busInfo,
    required List<String> seats,
    required Map<String, dynamic> passengerDetails,
    required Map<String, dynamic> paymentDetails,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final bookingData = {
      'userId': user.uid,
      'userEmail': user.email ?? '',
      'busInfo': busInfo,
      'seats': seats,
      'passengerDetails': passengerDetails,
      'paymentDetails': paymentDetails,
      'bookingTime': Timestamp.now(),
      'status': 'confirmed',
    };

    await _firestore.collection('bookings').add(bookingData);
  }
}
