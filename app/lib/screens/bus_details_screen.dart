import 'package:flutter/material.dart';
import '../models/bus_model.dart';
import '../services/firebase_service.dart';

class BusDetailsScreen extends StatefulWidget {
  static const routeName = '/bus-details';

  final BusModel bus;
  final DateTime travelDate;

  const BusDetailsScreen({
    Key? key,
    required this.bus,
    required this.travelDate,
  }) : super(key: key);

  @override
  _BusDetailsScreenState createState() => _BusDetailsScreenState();
}

class _BusDetailsScreenState extends State<BusDetailsScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  List<String> selectedSeats = [];
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cardController = TextEditingController();
  final _upiController = TextEditingController();

  bool _bookingInProgress = false;
  String? _errorMessage;
  String? _successMessage;

  void _toggleSeat(String seat) {
    setState(() {
      if (selectedSeats.contains(seat)) selectedSeats.remove(seat);
      else selectedSeats.add(seat);
    });
  }

  Future<void> _bookNow() async {
    if (selectedSeats.isEmpty) {
      setState(() {
        _errorMessage = 'Please select at least one seat.';
        _successMessage = null;
      });
      return;
    }
    if (_nameController.text.trim().isEmpty || _phoneController.text.trim().length < 8) {
      setState(() {
        _errorMessage = 'Enter valid passenger name and phone number.';
        _successMessage = null;
      });
      return;
    }
    final paymentMethod = _cardController.text.trim().isNotEmpty
        ? 'Card'
        : (_upiController.text.trim().isNotEmpty ? 'UPI' : null);
    if (paymentMethod == null) {
      setState(() {
        _errorMessage = 'Please enter card number or UPI ID.';
        _successMessage = null;
      });
      return;
    }

    setState(() {
      _bookingInProgress = true;
      _errorMessage = null;
      _successMessage = null;
    });
    try {
      await _firebaseService.saveBooking(
        busInfo: {
          'operator': widget.bus.operatorName,
          'source': widget.bus.source,
          'destination': widget.bus.destination,
          'departure_time': widget.bus.departureTime.toIso8601String(),
          'bus_type': widget.bus.busType,
          'travel_date': widget.travelDate.toIso8601String(),
          'price_per_seat': widget.bus.price,
        },
        seats: selectedSeats,
        passengerDetails: {
          'name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
        },
        paymentDetails: {
          'method': paymentMethod,
          'card': _cardController.text.trim(),
          'upi': _upiController.text.trim(),
          'amount': widget.bus.price * selectedSeats.length,
        },
      );
      setState(() {
        _successMessage = 'Booking successful!';
        selectedSeats.clear();
        _nameController.clear();
        _phoneController.clear();
        _cardController.clear();
        _upiController.clear();
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Booking failed: $e';
      });
    } finally {
      setState(() {
        _bookingInProgress = false;
      });
    }
  }

  Color _seatColor(Map<String, dynamic> seat) {
    if (seat['booked'] == true) return Colors.red.shade300;
    if (selectedSeats.contains(seat['number'])) return Colors.blue.shade600;
    return Colors.green.shade400;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cardController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bus = widget.bus;

    return Scaffold(
      appBar: AppBar(title: Text('${bus.operatorName} Details')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          Text('${bus.source} → ${bus.destination}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Departure: ${bus.departureTime}'),
          Text('Arrival: ${bus.arrivalTime}'),
          SizedBox(height: 12),
          Wrap(spacing: 8, children: bus.amenities.map((a) => Chip(label: Text(a))).toList()),
          SizedBox(height: 10),
          Text('Fare: ₹${bus.price.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          SizedBox(height: 14),
          Text('Select Seats:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: bus.seatMap.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.5,
            ),
            itemBuilder: (_, i) {
              final seat = bus.seatMap[i];
              final seatNum = seat['number'];
              final color = _seatColor(seat);
              return GestureDetector(
                onTap: seat['booked'] == true ? null : () => _toggleSeat(seatNum),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.black45),
                  ),
                  child: Text(seatNum, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              );
            },
          ),
          SizedBox(height: 20),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: 'Passenger Name', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          ),
          SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: 'Passenger Phone', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          ),
          SizedBox(height: 12),
          Text('Payment Info', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 6),
          TextField(
            controller: _cardController,
            decoration: InputDecoration(labelText: 'Card Number (optional if UPI provided)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 12),
          TextField(
            controller: _upiController,
            decoration: InputDecoration(labelText: 'UPI ID (optional if Card provided)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          ),
          SizedBox(height: 14),
          if (_errorMessage != null)
            Text(_errorMessage!, style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          if (_successMessage != null)
            Text(_successMessage!, style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          ElevatedButton(
            onPressed: _bookingInProgress ? null : _bookNow,
            child: _bookingInProgress
                ? CircularProgressIndicator(color: Colors.white)
                : Text('Confirm Booking (${selectedSeats.length} seats)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 16), shape: StadiumBorder()),
          )
        ]),
      ),
    );
  }
}
