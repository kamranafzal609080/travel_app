import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'package:travel_app/widgets/barcode_widget.dart';

class TripBoardingPassScreen extends StatefulWidget {
  final String bookingId;
  final Map<String, dynamic> flightData;

  const TripBoardingPassScreen({
    super.key,
    required this.bookingId,
    required this.flightData,
  });

  @override
  State<TripBoardingPassScreen> createState() =>
      _TripBoardingPassScreenState();
}

class _TripBoardingPassScreenState
    extends State<TripBoardingPassScreen> {
  bool _isCancelling = false;
  bool _isDownloading = false;

  // ============================================================
  // GET VALUE
  // ============================================================

  String _value(
      String key, [
        String fallback = '',
      ]) {
    final value = widget.flightData[key];

    if (value == null) {
      return fallback;
    }

    return value.toString().isEmpty
        ? fallback
        : value.toString();
  }

  // ============================================================
  // FORMAT DATE
  // ============================================================

  String _formatDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();

      return '${_monthName(date.month)} '
          '${date.day}, '
          '${date.year}';
    }

    if (value is DateTime) {
      return '${_monthName(value.month)} '
          '${value.day}, '
          '${value.year}';
    }

    return 'Date unavailable';
  }

  String _monthName(int month) {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    if (month < 1 || month > 12) {
      return '';
    }

    return months[month];
  }

  // ============================================================
  // CALCULATE DURATION
  // ============================================================

  String _calculateDuration() {
    final departure =
    _value('departureTime');

    final arrival =
    _value('arrivalTime');

    if (departure.isEmpty ||
        arrival.isEmpty) {
      return '--';
    }

    try {
      final depParts =
      departure.split(':');

      final arrParts =
      arrival.split(':');

      final dep = DateTime(
        2000,
        1,
        1,
        int.parse(depParts[0]),
        int.parse(depParts[1]),
      );

      var arr = DateTime(
        2000,
        1,
        1,
        int.parse(arrParts[0]),
        int.parse(arrParts[1]),
      );

      if (arr.isBefore(dep)) {
        arr = arr.add(
          const Duration(days: 1),
        );
      }

      final difference =
      arr.difference(dep);

      final hours =
          difference.inHours;

      final minutes =
          difference.inMinutes % 60;

      return '${hours.toString().padLeft(2, '0')}h '
          '${minutes.toString().padLeft(2, '0')}m';
    } catch (_) {
      return '--';
    }
  }

  // ============================================================
  // DOWNLOAD TICKET
  // SAME LOGIC AS HOME FLIGHT BOARDING PASS
  // ============================================================

  Future<void> _downloadTicket() async {
    if (_isDownloading) return;

    setState(() {
      _isDownloading = true;
    });

    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,

          build: (pw.Context context) {
            return pw.Padding(
              padding:
              const pw.EdgeInsets.all(40),

              child: pw.Column(
                crossAxisAlignment:
                pw.CrossAxisAlignment.start,

                children: [
                  pw.Text(
                    'Boarding Pass',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight:
                      pw.FontWeight.bold,
                    ),
                  ),

                  pw.SizedBox(
                    height: 30,
                  ),

                  pw.Text(
                    'Passenger: Passenger',
                  ),

                  pw.SizedBox(
                    height: 20,
                  ),

                  pw.Divider(),

                  pw.SizedBox(
                    height: 20,
                  ),

                  // FROM / TO
                  pw.Row(
                    mainAxisAlignment:
                    pw.MainAxisAlignment
                        .spaceBetween,

                    children: [
                      pw.Column(
                        crossAxisAlignment:
                        pw.CrossAxisAlignment
                            .start,

                        children: [
                          pw.Text('From'),

                          pw.Text(
                            _value(
                              'fromCode',
                              'NYC',
                            ),

                            style:
                            pw.TextStyle(
                              fontSize: 18,
                              fontWeight:
                              pw.FontWeight
                                  .bold,
                            ),
                          ),

                          pw.Text(
                            _value(
                              'fromCity',
                              'New York',
                            ),
                          ),
                        ],
                      ),

                      pw.Column(
                        crossAxisAlignment:
                        pw.CrossAxisAlignment
                            .end,

                        children: [
                          pw.Text('To'),

                          pw.Text(
                            _value(
                              'toCode',
                              'SIN',
                            ),

                            style:
                            pw.TextStyle(
                              fontSize: 18,
                              fontWeight:
                              pw.FontWeight
                                  .bold,
                            ),
                          ),

                          pw.Text(
                            _value(
                              'toCity',
                              'Singapore',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  pw.SizedBox(
                    height: 30,
                  ),

                  // DATE / TIME
                  pw.Row(
                    mainAxisAlignment:
                    pw.MainAxisAlignment
                        .spaceBetween,

                    children: [
                      _pdfDetail(
                        'Date',
                        _formatDate(
                          widget.flightData[
                          'startDate'],
                        ),
                      ),

                      _pdfDetail(
                        'Time',
                        _value(
                          'departureTime',
                          '19:00',
                        ),
                      ),
                    ],
                  ),

                  pw.SizedBox(
                    height: 20,
                  ),

                  // SEAT / GATE
                  pw.Row(
                    mainAxisAlignment:
                    pw.MainAxisAlignment
                        .spaceBetween,

                    children: [
                      _pdfDetail(
                        'Seat',
                        _value(
                          'seat',
                          'B2',
                        ),
                      ),

                      _pdfDetail(
                        'Gate',
                        _value(
                          'gate',
                          'B2',
                        ),
                      ),
                    ],
                  ),

                  pw.SizedBox(
                    height: 20,
                  ),

                  // FLIGHT / CLASS
                  pw.Row(
                    mainAxisAlignment:
                    pw.MainAxisAlignment
                        .spaceBetween,

                    children: [
                      _pdfDetail(
                        'Flight No',
                        _value(
                          'flightNo',
                          'RD8CV',
                        ),
                      ),

                      _pdfDetail(
                        'Class',
                        _value(
                          'flightClass',
                          'Economy',
                        ),
                      ),
                    ],
                  ),

                  pw.SizedBox(
                    height: 20,
                  ),

                  // AIRLINE / DURATION
                  pw.Row(
                    mainAxisAlignment:
                    pw.MainAxisAlignment
                        .spaceBetween,

                    children: [
                      _pdfDetail(
                        'Airline',
                        _value(
                          'airlineName',
                          'Airline',
                        ),
                      ),

                      _pdfDetail(
                        'Duration',
                        _calculateDuration(),
                      ),
                    ],
                  ),

                  pw.SizedBox(
                    height: 50,
                  ),

                  pw.Center(
                    child: pw.Text(
                      'Enjoy your flight!',
                      style:
                      pw.TextStyle(
                        fontSize: 14,
                        fontWeight:
                        pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

      // SAME PRINTING LOGIC
      await Printing.layoutPdf(
        onLayout:
            (PdfPageFormat format) async {
          return pdf.save();
        },
      );

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              'Ticket downloaded successfully!',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              'Failed to download ticket: $e',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  // ============================================================
  // PDF DETAIL
  // ============================================================

  pw.Widget _pdfDetail(
      String label,
      String value,
      ) {
    return pw.Column(
      crossAxisAlignment:
      pw.CrossAxisAlignment.start,

      children: [
        pw.Text(
          label,
          style:
          const pw.TextStyle(
            fontSize: 10,
          ),
        ),

        pw.Text(
          value,
          style:
          pw.TextStyle(
            fontSize: 12,
            fontWeight:
            pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // CANCEL FLIGHT
  // ============================================================

  Future<void> _cancelFlight() async {
    if (_isCancelling) return;

    final shouldCancel =
    await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title:
          const Text(
            'Cancel Flight?',
          ),

          content:
          const Text(
            'Are you sure you want to cancel this flight?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },

              child:
              const Text('No'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },

              child:
              const Text(
                'Yes, Cancel',
                style:
                TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldCancel != true) {
      return;
    }

    setState(() {
      _isCancelling = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(widget.bookingId)
          .update({
        'bookingStatus':
        'cancelled',

        'updatedAt':
        FieldValue
            .serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Flight cancelled successfully.',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Unable to cancel flight: $e',
          ),
        ),
      );

      setState(() {
        _isCancelling = false;
      });
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
      BuildContext context,
      ) {
    final fromCode =
    _value(
      'fromCode',
      'NYC',
    );

    final fromCity =
    _value(
      'fromCity',
      'New York',
    );

    final toCode =
    _value(
      'toCode',
      'SIN',
    );

    final toCity =
    _value(
      'toCity',
      'Singapore',
    );

    final departureTime =
    _value(
      'departureTime',
      '19:00',
    );

    final arrivalTime =
    _value(
      'arrivalTime',
      '01:30',
    );

    final airlineName =
    _value(
      'airlineName',
      'Airline',
    );

    final flightNo =
    _value(
      'flightNo',
      'RD8CV',
    );

    final gate =
    _value(
      'gate',
      'B2',
    );

    final seat =
    _value(
      'seat',
      'B2',
    );

    final flightClass =
    _value(
      'flightClass',
      'Economy',
    );

    final departureDate =
    _formatDate(
      widget.flightData[
      'startDate'],
    );

    final duration =
    _calculateDuration();

    final barcodeData =
        '${widget.bookingId}-$flightNo-$seat';

    return Scaffold(
      backgroundColor:
      Theme.of(context)
          .scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor:
        Theme.of(context)
            .scaffoldBackgroundColor,

        elevation: 0,

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color:
            Theme.of(context)
                .colorScheme
                .onSurface,
          ),

          onPressed: () =>
              Navigator.pop(context),
        ),

        title: Text(
          'Boarding Pass',

          style: TextStyle(
            color:
            Theme.of(context)
                .colorScheme
                .onSurface,

            fontWeight:
            FontWeight.w700,

            fontSize: 18,
          ),
        ),

        centerTitle: true,
      ),

      body:
      SingleChildScrollView(
        padding:
        const EdgeInsets.symmetric(
          horizontal: 24,
        ),

        child: Column(
          children: [
            const SizedBox(
              height: 15,
            ),

            // ==================================================
            // BOARDING PASS CARD
            // ==================================================

            Container(
              width: double.infinity,

              padding:
              const EdgeInsets.all(
                12,
              ),

              decoration:
              BoxDecoration(
                color:
                Theme.of(context)
                    .brightness ==
                    Brightness.dark
                    ? const Color(
                  0xFF1E1E1E,
                )
                    : const Color(
                  0xFFEAF7FF,
                ),

                borderRadius:
                BorderRadius.circular(
                  35,
                ),
              ),

              child: Container(
                decoration:
                BoxDecoration(
                  color:
                  Theme.of(context)
                      .colorScheme
                      .surface,

                  borderRadius:
                  BorderRadius.circular(
                    28,
                  ),
                ),

                child: Column(
                  children: [
                    // ==========================================
                    // PASSENGER
                    // ==========================================

                    Padding(
                      padding:
                      const EdgeInsets.fromLTRB(
                        20,
                        25,
                        20,
                        20,
                      ),

                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 25,

                            backgroundColor:
                            Color(
                              0xFFF3FAFF,
                            ),

                            child: Icon(
                              Icons.person,

                              color:
                              AppColors
                                  .primaryBlue,
                            ),
                          ),

                          const SizedBox(
                            width: 15,
                          ),

                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                            children: [
                              Text(
                                'Passenger',

                                style:
                                TextStyle(
                                  fontSize: 15,
                                  fontWeight:
                                  FontWeight
                                      .w700,

                                  color:
                                  Theme.of(
                                    context,
                                  )
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),

                              const SizedBox(
                                height: 2,
                              ),

                              Text(
                                'Booking #${widget.bookingId.substring(
                                  0,
                                  widget.bookingId.length >
                                      8
                                      ? 8
                                      : widget
                                      .bookingId
                                      .length,
                                )}',

                                style:
                                const TextStyle(
                                  fontSize: 11,
                                  color:
                                  AppColors
                                      .secondaryGrey,
                                ),
                              ),
                            ],
                          ),

                          const Spacer(),

                          const Icon(
                            Icons
                                .airplanemode_active,

                            color:
                            AppColors
                                .primaryBlue,

                            size: 32,
                          ),
                        ],
                      ),
                    ),

                    _buildTicketDivider(
                      context,
                    ),

                    // ==========================================
                    // ROUTE
                    // ==========================================

                    Padding(
                      padding:
                      const EdgeInsets.fromLTRB(
                        25,
                        25,
                        25,
                        30,
                      ),

                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,

                            children: [
                              _buildLocationCode(
                                fromCode,
                                const Color(
                                  0xFFFFB547,
                                ),
                              ),

                              Expanded(
                                child:
                                Padding(
                                  padding:
                                  const EdgeInsets
                                      .symmetric(
                                    horizontal: 12,
                                  ),

                                  child: Row(
                                    children: [
                                      const Expanded(
                                        child:
                                        _DashedLine(),
                                      ),

                                      const Padding(
                                        padding:
                                        EdgeInsets
                                            .symmetric(
                                          horizontal: 8,
                                        ),

                                        child: Icon(
                                          Icons
                                              .airplanemode_active,

                                          color:
                                          AppColors
                                              .primaryBlue,

                                          size: 20,
                                        ),
                                      ),

                                      const Expanded(
                                        child:
                                        _DashedLine(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              _buildLocationCode(
                                toCode,
                                const Color(
                                  0xFF7A6AFE,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 5,
                          ),

                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,

                            children: [
                              Text(
                                fromCity,

                                style:
                                const TextStyle(
                                  fontSize: 12,
                                  color:
                                  AppColors
                                      .secondaryGrey,
                                  fontWeight:
                                  FontWeight
                                      .w500,
                                ),
                              ),

                              Text(
                                duration,

                                style:
                                TextStyle(
                                  fontSize: 13,
                                  fontWeight:
                                  FontWeight
                                      .w800,

                                  color:
                                  Theme.of(
                                    context,
                                  )
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),

                              Text(
                                toCity,

                                style:
                                const TextStyle(
                                  fontSize: 12,
                                  color:
                                  AppColors
                                      .secondaryGrey,
                                  fontWeight:
                                  FontWeight
                                      .w500,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 35,
                          ),

                          // TIMES
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,

                            children: [
                              Text(
                                departureTime,

                                style:
                                TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                  FontWeight
                                      .w800,

                                  color:
                                  Theme.of(
                                    context,
                                  )
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),

                              Text(
                                arrivalTime,

                                style:
                                TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                  FontWeight
                                      .w800,

                                  color:
                                  Theme.of(
                                    context,
                                  )
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 4,
                          ),

                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,

                            children: [
                              Text(
                                departureDate,

                                style:
                                const TextStyle(
                                  fontSize: 11,
                                  color:
                                  AppColors
                                      .secondaryGrey,
                                  fontWeight:
                                  FontWeight
                                      .w500,
                                ),
                              ),

                              Text(
                                departureDate,

                                style:
                                const TextStyle(
                                  fontSize: 11,
                                  color:
                                  AppColors
                                      .secondaryGrey,
                                  fontWeight:
                                  FontWeight
                                      .w500,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 45,
                          ),

                          // DETAILS
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,

                            children: [
                              _buildDetailItem(
                                'Gate',
                                gate,
                                context,
                              ),

                              _buildDetailItem(
                                'Seat',
                                seat,
                                context,
                              ),

                              _buildDetailItem(
                                'Flight No',
                                flightNo,
                                context,
                              ),

                              _buildDetailItem(
                                'Class',
                                flightClass,
                                context,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    _buildTicketDivider(
                      context,
                    ),

                    // ==========================================
                    // BARCODE
                    // ==========================================

                    Padding(
                      padding:
                      const EdgeInsets.fromLTRB(
                        24,
                        30,
                        24,
                        35,
                      ),

                      child: Column(
                        children: [
                          const Text(
                            'Scan this barcode!',

                            style:
                            TextStyle(
                              fontSize: 12,
                              color:
                              AppColors
                                  .secondaryGrey,
                              fontWeight:
                              FontWeight
                                  .w600,
                            ),
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          BarcodeWidget(
                            data:
                            barcodeData,

                            height: 70,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 40,
            ),

            // ==================================================
            // DOWNLOAD BUTTON
            // ==================================================

            PrimaryButton(
              text:
              _isDownloading
                  ? 'Generating...'
                  : 'Download Ticket',

              onPressed:
              _isDownloading
                  ? null
                  : _downloadTicket,
            ),

            const SizedBox(
              height: 12,
            ),

            // ==================================================
            // CANCEL BUTTON
            // ==================================================

            SizedBox(
              width: double.infinity,
              height: 52,

              child:
              ElevatedButton(
                onPressed:
                _isCancelling
                    ? null
                    : _cancelFlight,

                style:
                ElevatedButton.styleFrom(
                  backgroundColor:
                  const Color(
                    0xFFFFECEC,
                  ),

                  foregroundColor:
                  const Color(
                    0xFFFF5E5E,
                  ),

                  elevation: 0,

                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(
                      26,
                    ),
                  ),
                ),

                child:
                _isCancelling
                    ? const SizedBox(
                  width: 20,
                  height: 20,

                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Text(
                  'Cancel This Flight',

                  style:
                  TextStyle(
                    fontSize: 14,
                    fontWeight:
                    FontWeight
                        .w600,
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 30,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // LOCATION
  // ============================================================

  Widget _buildLocationCode(
      String code,
      Color color,
      ) {
    return Text(
      code,

      style:
      TextStyle(
        fontSize: 17,
        fontWeight:
        FontWeight.w800,
        color: color,
      ),
    );
  }

  // ============================================================
  // DETAIL
  // ============================================================

  Widget _buildDetailItem(
      String label,
      String value,
      BuildContext context,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,

      children: [
        Text(
          label,

          style:
          const TextStyle(
            fontSize: 11,
            color:
            AppColors
                .secondaryGrey,
            fontWeight:
            FontWeight.w500,
          ),
        ),

        const SizedBox(
          height: 6,
        ),

        Text(
          value,

          style:
          TextStyle(
            fontSize: 13,
            fontWeight:
            FontWeight.w800,

            color:
            Theme.of(context)
                .colorScheme
                .onSurface,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // TICKET DIVIDER
  // ============================================================

  Widget _buildTicketDivider(
      BuildContext context,
      ) {
    final cutoutColor =
    Theme.of(context)
        .brightness ==
        Brightness.dark
        ? const Color(
      0xFF1E1E1E,
    )
        : const Color(
      0xFFEAF7FF,
    );

    return Stack(
      alignment:
      Alignment.center,

      children: [
        const Padding(
          padding:
          EdgeInsets.symmetric(
            horizontal: 10,
          ),

          child:
          _DashedLine(),
        ),

        Row(
          mainAxisAlignment:
          MainAxisAlignment
              .spaceBetween,

          children: [
            Container(
              width: 14,
              height: 28,

              decoration:
              BoxDecoration(
                color:
                cutoutColor,

                borderRadius:
                const BorderRadius
                    .only(
                  topRight:
                  Radius.circular(
                    14,
                  ),

                  bottomRight:
                  Radius.circular(
                    14,
                  ),
                ),
              ),
            ),

            Container(
              width: 14,
              height: 28,

              decoration:
              BoxDecoration(
                color:
                cutoutColor,

                borderRadius:
                const BorderRadius
                    .only(
                  topLeft:
                  Radius.circular(
                    14,
                  ),

                  bottomLeft:
                  Radius.circular(
                    14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================================
// DASHED LINE
// ============================================================

class _DashedLine
    extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(
      BuildContext context,
      ) {
    return LayoutBuilder(
      builder: (
          context,
          constraints,
          ) {
        final boxWidth =
        constraints
            .constrainWidth();

        const dashWidth =
        4.0;

        const dashSpace =
        3.0;

        final dashCount =
        (boxWidth /
            (dashWidth +
                dashSpace))
            .floor();

        return Flex(
          mainAxisAlignment:
          MainAxisAlignment
              .spaceBetween,

          direction:
          Axis.horizontal,

          children:
          List.generate(
            dashCount,
                (_) {
              return const SizedBox(
                width: dashWidth,
                height: 1,

                child:
                DecoratedBox(
                  decoration:
                  BoxDecoration(
                    color:
                    AppColors
                        .greyBorder,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}