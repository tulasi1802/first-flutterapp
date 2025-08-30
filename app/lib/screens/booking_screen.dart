import 'package:flutter/material.dart';
import 'bus_details_screen.dart';
import '../models/bus_model.dart';

// Restrict From and To to these three locations
const List<String> locations = ['Mumbai', 'Delhi', 'Bangalore'];

// Prebuilt demo buses to show, minimum 5 per route
final List<BusModel> demoBuses = [
  // 5 from Mumbai → Delhi
  ...List.generate(5, (i) => BusModel(
    id: 'MD$i',
    operatorName: 'Express Line $i',
    source: 'Mumbai',
    destination: 'Delhi',
    departureTime: DateTime.now().add(Duration(days: i, hours: 8)),
    arrivalTime: DateTime.now().add(Duration(days: i, hours: 20)),
    busType: i % 2 == 0 ? 'AC' : 'Non-AC',
    seatMap: List.generate(40, (j) => {'number': 'M${j+1}', 'booked': false}),
    price: 1200 + i * 100,
    rating: 4.0 + 0.1 * i,
    amenities: ['WiFi', 'Water Bottle', if (i % 2 == 0) 'Blanket'],
    imageUrl: '',
  )),
  // 5 from Delhi → Bangalore
  ...List.generate(5, (i) => BusModel(
    id: 'DB$i',
    operatorName: 'Volvo Travels $i',
    source: 'Delhi',
    destination: 'Bangalore',
    departureTime: DateTime.now().add(Duration(days: i, hours: 9)),
    arrivalTime: DateTime.now().add(Duration(days: i, hours: 22)),
    busType: i % 2 == 1 ? 'AC' : 'Non-AC',
    seatMap: List.generate(40, (j) => {'number': 'D${j+1}', 'booked': false}),
    price: 1500 + i * 120,
    rating: 4.1 + i * 0.1,
    amenities: ['Charger', 'WiFi', if (i % 2 == 1) 'Snacks'],
    imageUrl: '',
  )),
  // 5 from Bangalore → Mumbai
  ...List.generate(5, (i) => BusModel(
    id: 'BM$i',
    operatorName: 'MegaBus $i',
    source: 'Bangalore',
    destination: 'Mumbai',
    departureTime: DateTime.now().add(Duration(days: i, hours: 7)),
    arrivalTime: DateTime.now().add(Duration(days: i, hours: 19)),
    busType: i % 2 == 0 ? 'Non-AC' : 'AC',
    seatMap: List.generate(40, (j) => {'number': 'B${j+1}', 'booked': false}),
    price: 1000 + i * 100,
    rating: 4.3,
    amenities: ['WiFi', 'Charger'],
    imageUrl: '',
  )),
];

class BookingScreen extends StatefulWidget {
  static const String routeName = '/booking';
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String? _from;
  String? _to;
  DateTime? _date;
  List<BusModel> _results = [];

  void _selectDate() async {
    final now = DateTime.now();
    final dt = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(Duration(days: 30)),
    );
    if (dt != null) setState(() => _date = dt);
  }

  void _search() {
    if (_from == null || _to == null || _date == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please select all fields')));
      return;
    }
    final res = demoBuses.where((bus) =>
      bus.source == _from && bus.destination == _to
    ).take(5).toList();

    setState(() {
      _results = res;
    });
  }

  Widget _busCard(BusModel bus) {
    return Card(
      elevation: 5,
      margin: EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => Navigator.pushNamed(context, BusDetailsScreen.routeName, arguments: {
          'bus': bus,
          'travelDate': _date!,
        }),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.directions_bus, size: 70, color: Colors.blue),
              SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(bus.operatorName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text('${bus.source} → ${bus.destination}', style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(height: 4),
                  Text('Dep: ${bus.departureTime.hour}:${bus.departureTime.minute.toString().padLeft(2,'0')}, '
                       'Arr: ${bus.arrivalTime.hour}:${bus.arrivalTime.minute.toString().padLeft(2,'0')}'),
                  SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: bus.amenities.map((e) => Chip(label: Text(e))).toList(),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('\u20B9${bus.price.toStringAsFixed(0)}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Row(children: [
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        SizedBox(width: 4),
                        Text(bus.rating.toStringAsFixed(1)),
                      ])
                    ],
                  )
                ]),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pick Route & Date')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: InputDecoration(labelText: 'From', border: OutlineInputBorder()),
              hint: Text('Select Source'),
              value: _from,
              items: locations.map((loc) => DropdownMenuItem(value: loc, child: Text(loc))).toList(),
              onChanged: (val) => setState(() => _from = val),
            ),
            SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(labelText: 'To', border: OutlineInputBorder()),
              hint: Text('Select Destination'),
              value: _to,
              items: locations.map((loc) => DropdownMenuItem(value: loc, child: Text(loc))).toList(),
              onChanged: (val) => setState(() => _to = val),
            ),
            SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: Icon(Icons.date_range),
                  label: Text(_date == null
                    ? 'Pick Travel Date'
                    : '${_date!.day}/${_date!.month}/${_date!.year}'),
                  onPressed: _selectDate,
                  style: ElevatedButton.styleFrom(shape: StadiumBorder()),
                ),
              ),
            ]),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                child: Text('Search Buses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                onPressed: _search,
                style: ElevatedButton.styleFrom(shape: StadiumBorder(), padding: EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
            SizedBox(height: 12),
            Expanded(
              child: _results.isEmpty
                  ? Center(child: Text('No buses found for selected route/date'))
                  : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (_, idx) => _busCard(_results[idx]),
                  ),
            )
          ],
        ),
      ),
    );
  }
}
