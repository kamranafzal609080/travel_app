import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/models/flight_model.dart';
import 'package:travel_app/widgets/primary_button.dart';
import 'package:travel_app/widgets/barcode_widget.dart';

class BoardingPassScreen extends StatefulWidget {
  final FlightModel? flight;
  final String seat;

  const BoardingPassScreen({
    super.key,
    this.flight,
    this.seat = 'B2',
  });

  @override
  State<BoardingPassScreen> createState() => _BoardingPassScreenState();
}

class _BoardingPassScreenState extends State<BoardingPassScreen> {
  bool _isDownloading = false;

  Future<void> _downloadTicket() async {
    if (widget.flight == null) return;
    setState(() => _isDownloading = true);
    try {
      final pdf = pw.Document();
      final flight = widget.flight!;

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Padding(
              padding: const pw.EdgeInsets.all(40),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Boarding Pass', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 30),
                  pw.Text('Passenger: MD Rafi Islam'),
                  pw.SizedBox(height: 20),
                  pw.Divider(),
                  pw.SizedBox(height: 20),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('From'),
                          pw.Text(flight.fromCode, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                          pw.Text(flight.fromCity),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text('To'),
                          pw.Text(flight.toCode, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                          pw.Text(flight.toCity),
                        ],
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 30),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      _pdfDetail('Date', DateFormat('dd MMM, yyyy').format(flight.date)),
                      _pdfDetail('Time', flight.departureTime),
                    ],
                  ),
                  pw.SizedBox(height: 20),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      _pdfDetail('Seat', widget.seat),
                      _pdfDetail('Gate', flight.gate),
                    ],
                  ),
                  pw.SizedBox(height: 20),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      _pdfDetail('Flight No', flight.flightNo),
                      _pdfDetail('Class', flight.flightClass),
                    ],
                  ),
                  pw.SizedBox(height: 50),
                  pw.Center(child: pw.Text('Enjoy your flight with ${flight.airlineName}!')),
                ],
              ),
            );
          },
        ),
      );

      await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ticket downloaded successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to download ticket: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  pw.Widget _pdfDetail(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
        pw.Text(value, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayFlight = widget.flight;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Boarding Pass',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 15),
            // Boarding Pass Card Container with Blue Border
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? const Color(0xFF1E1E1E) : const Color(0xFFEAF7FF),
                borderRadius: BorderRadius.circular(35),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    // Passenger Info Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 25,
                            backgroundColor: Color(0xFFF3FAFF),
                            child: Icon(Icons.person, color: AppColors.primaryBlue),
                          ),
                          const SizedBox(width: 15),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MD Rafi Islam', // Demo name
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Passenger',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.secondaryGrey,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          if (displayFlight != null)
                            Image.network(
                              displayFlight.airlineLogo,
                              width: 38,
                              errorBuilder: (_, __, ___) => const Icon(Icons.airplanemode_active, color: AppColors.primaryBlue),
                            ),
                        ],
                      ),
                    ),

                    // Dashed Line with Cutouts
                    _buildTicketDivider(context),

                    // Flight Info Section
                    if (displayFlight != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(25, 25, 25, 30),
                        child: Column(
                          children: [
                            // NYC --- SIN
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildLocationCode(displayFlight.fromCode, const Color(0xFFFFB547)),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: Row(
                                      children: [
                                        const Expanded(child: _DashedLine()),
                                        const Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 8),
                                          child: Icon(
                                            Icons.airplanemode_active,
                                            color: AppColors.primaryBlue,
                                            size: 20,
                                          ),
                                        ),
                                        const Expanded(child: _DashedLine()),
                                      ],
                                    ),
                                  ),
                                ),
                                _buildLocationCode(displayFlight.toCode, const Color(0xFF7A6AFE)),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  displayFlight.fromCity,
                                  style: const TextStyle(fontSize: 12, color: AppColors.secondaryGrey, fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  displayFlight.duration,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                Text(
                                  displayFlight.toCity,
                                  style: const TextStyle(fontSize: 12, color: AppColors.secondaryGrey, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            const SizedBox(height: 35),
                            // Times
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  displayFlight.departureTime,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                Text(
                                  displayFlight.arrivalTime,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormat('MMMM dd, yyyy').format(displayFlight.date),
                                  style: const TextStyle(fontSize: 11, color: AppColors.secondaryGrey, fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  DateFormat('MMMM dd, yyyy').format(displayFlight.date), // Assuming same day for now
                                  style: const TextStyle(fontSize: 11, color: AppColors.secondaryGrey, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            const SizedBox(height: 45),
                            // Grid of details
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildDetailItem('Gate', displayFlight.gate, context),
                                _buildDetailItem('Seat', widget.seat, context),
                                _buildDetailItem('Flight No', displayFlight.flightNo, context),
                                _buildDetailItem('Class', displayFlight.flightClass, context),
                              ],
                            ),
                          ],
                        ),
                      ),

                    // Dashed Line with Cutouts
                    _buildTicketDivider(context),

                    // Barcode Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 30, 24, 35),
                      child: Column(
                        children: [
                          const Text(
                            'Scan this barcode!',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.secondaryGrey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 20),
                          BarcodeWidget(
                            data: "PASSENGER-${displayFlight?.id ?? 'DEMO'}",
                            height: 70,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 45),
            PrimaryButton(
              text: _isDownloading ? 'Generating...' : 'Download Ticket',
              onPressed: _isDownloading ? null : _downloadTicket,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCode(String code, Color color) {
    return Row(
      children: [
        if (code == 'SIN') ...[
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
        ],
        Text(
          code,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        if (code == 'NYC') ...[
          const SizedBox(width: 8),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
      ],
    );
  }

  Widget _buildDetailItem(String label, String value, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.secondaryGrey, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildTicketDivider(BuildContext context) {
    final cutoutColor = Theme.of(context).brightness == Brightness.dark 
        ? const Color(0xFF1E1E1E) : const Color(0xFFEAF7FF);
    return Stack(
      alignment: Alignment.center,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: _DashedLine(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 14,
              height: 28,
              decoration: BoxDecoration(
                color: cutoutColor,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                ),
              ),
            ),
            Container(
              width: 14,
              height: 28,
              decoration: BoxDecoration(
                color: cutoutColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 4.0;
        const dashSpace = 3.0;
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return const SizedBox(
              width: dashWidth,
              height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.greyBorder),
              ),
            );
          }),
        );
      },
    );
  }
}
