import 'package:flutter/material.dart';

class BarcodeWidget extends StatelessWidget {
  final String data;
  final double width;
  final double height;

  const BarcodeWidget({
    super.key,
    required this.data,
    this.width = double.infinity,
    this.height = 70,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: _generateBars(),
      ),
    );
  }

  List<Widget> _generateBars() {
    // Generate deterministic barcode-like bars based on the input data string
    List<Widget> bars = [];
    final charCodes = data.codeUnits;
    
    for (int i = 0; i < charCodes.length; i++) {
      int code = charCodes[i];
      
      // Use bits of the char code to determine bar widths
      for (int bit = 0; bit < 4; bit++) {
        bool isBlack = (code >> bit) % 2 == 0;
        double barWidth = ((code >> (bit + 1)) % 3 + 1).toDouble();
        
        bars.add(
          Container(
            width: barWidth,
            height: height,
            color: isBlack ? Colors.black : Colors.white,
          ),
        );
      }
      
      // Add a separator space
      bars.add(
        const SizedBox(width: 1),
      );
    }
    
    return bars;
  }
}
