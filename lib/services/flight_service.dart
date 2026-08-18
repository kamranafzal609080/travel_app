import 'package:travel_app/models/flight_model.dart';
import 'package:travel_app/data/dummy_flights.dart';

class FlightService {
  // Deterministic availability: 
  // Flights are available on even days of the month.
  // This ensures consistency when the app is reopened.
  Future<List<FlightModel>> getFlightsForDate(DateTime date) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    if (date.day % 2 != 0) {
      // Odd days have no flights for demo purposes
      return [];
    }

    // Even days return the dummy flights but with the selected date
    return dummyFlights.map((f) => f.copyWith(date: date)).toList();
  }
}
