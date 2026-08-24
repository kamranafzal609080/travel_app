import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

class BoardingPassPdfService {
  static Future<File> generateAndSave({
    required String bookingId,
    required String passengerName,
    required String fromCode,
    required String fromCity,
    required String toCode,
    required String toCity,
    required String departureTime,
    required String arrivalTime,
    required String date,
    required String airlineName,
    required String flightNo,
    required String gate,
    required String seat,
    required String flightClass,
    required String duration,
  }) async {
    final pdf = pw.Document();

    final logoBytes = await rootBundle
        .load('assets/images/popular_package.jpeg');

    final logoImage =
    pw.MemoryImage(
      logoBytes.buffer.asUint8List(),
    );

    pdf.addPage(
      pw.Page(
        margin:
        const pw.EdgeInsets.all(24),
        build: (context) {
          return pw.Container(
            padding:
            const pw.EdgeInsets.all(20),
            decoration:
            pw.BoxDecoration(
              border:
              pw.Border.all(
                width: 2,
              ),
              borderRadius:
              pw.BorderRadius.circular(
                20,
              ),
            ),
            child: pw.Column(
              crossAxisAlignment:
              pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  children: [
                    pw.Container(
                      width: 45,
                      height: 45,
                      child:
                      pw.Image(
                        logoImage,
                      ),
                    ),
                    pw.SizedBox(
                      width: 12,
                    ),
                    pw.Text(
                      'BOARDING PASS',
                      style:
                      pw.TextStyle(
                        fontSize: 20,
                        fontWeight:
                        pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(
                  height: 25,
                ),

                pw.Text(
                  passengerName,
                  style:
                  pw.TextStyle(
                    fontSize: 16,
                    fontWeight:
                    pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(
                  height: 20,
                ),

                pw.Row(
                  mainAxisAlignment:
                  pw.MainAxisAlignment
                      .spaceBetween,
                  children: [
                    _location(
                      fromCode,
                      fromCity,
                    ),

                    pw.Text(
                      '✈',
                      style:
                      const pw.TextStyle(
                        fontSize: 20,
                      ),
                    ),

                    _location(
                      toCode,
                      toCity,
                    ),
                  ],
                ),

                pw.SizedBox(
                  height: 25,
                ),

                pw.Divider(),

                pw.SizedBox(
                  height: 15,
                ),

                _detail(
                  'Date',
                  date,
                ),

                _detail(
                  'Departure',
                  departureTime,
                ),

                _detail(
                  'Arrival',
                  arrivalTime,
                ),

                _detail(
                  'Airline',
                  airlineName,
                ),

                _detail(
                  'Flight No',
                  flightNo,
                ),

                _detail(
                  'Gate',
                  gate,
                ),

                _detail(
                  'Seat',
                  seat,
                ),

                _detail(
                  'Class',
                  flightClass,
                ),

                _detail(
                  'Duration',
                  duration,
                ),

                pw.SizedBox(
                  height: 20,
                ),

                pw.Divider(),

                pw.SizedBox(
                  height: 15,
                ),

                pw.Center(
                  child: pw.BarcodeWidget(
                    barcode:
                    pw.Barcode.code128(),
                    data:
                    '$bookingId-$flightNo-$seat',
                    width: 250,
                    height: 70,
                  ),
                ),

                pw.SizedBox(
                  height: 10,
                ),

                pw.Center(
                  child: pw.Text(
                    'Booking ID: $bookingId',
                    style:
                    const pw.TextStyle(
                      fontSize: 9,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    final directory =
    await getApplicationDocumentsDirectory();

    final file = File(
      '${directory.path}/boarding_pass_$bookingId.pdf',
    );

    await file.writeAsBytes(
      await pdf.save(),
    );

    return file;
  }

  static pw.Widget _location(
      String code,
      String city,
      ) {
    return pw.Column(
      children: [
        pw.Text(
          code,
          style:
          pw.TextStyle(
            fontSize: 24,
            fontWeight:
            pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(
          height: 4,
        ),
        pw.Text(
          city,
          style:
          const pw.TextStyle(
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  static pw.Widget _detail(
      String label,
      String value,
      ) {
    return pw.Padding(
      padding:
      const pw.EdgeInsets.only(
        bottom: 8,
      ),
      child: pw.Row(
        mainAxisAlignment:
        pw.MainAxisAlignment
            .spaceBetween,
        children: [
          pw.Text(
            label,
            style:
            const pw.TextStyle(
              fontSize: 11,
            ),
          ),
          pw.Text(
            value,
            style:
            pw.TextStyle(
              fontSize: 11,
              fontWeight:
              pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}