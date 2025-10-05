import 'package:flutter/material.dart';

class JsonDataFormat extends StatelessWidget {
  const JsonDataFormat({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Format des données',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Sikapay envoie ces données en JSON via POST :',
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(6.0),
              border: Border.all(color: Colors.grey[700]!),
            ),
            child: RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  height: 1.5,
                  color: Colors.white,
                ),
                children: [
                  TextSpan(text: '{\n'),
                  TextSpan(text: '  '),
                  TextSpan(
                    text: '"operator"',
                    style: TextStyle(color: Colors.orange),
                  ),
                  TextSpan(text: ': '),
                  TextSpan(
                    text: '"mpesa"',
                    style: TextStyle(color: Colors.green),
                  ),
                  TextSpan(text: ',\n'),
                  TextSpan(text: '  '),
                  TextSpan(
                    text: '"amount"',
                    style: TextStyle(color: Colors.orange),
                  ),
                  TextSpan(text: ': '),
                  TextSpan(
                    text: '2500',
                    style: TextStyle(color: Colors.lightBlue),
                  ),
                  TextSpan(text: ',\n'),
                  TextSpan(text: '  '),
                  TextSpan(
                    text: '"currency"',
                    style: TextStyle(color: Colors.orange),
                  ),
                  TextSpan(text: ': '),
                  TextSpan(
                    text: '"KSH"',
                    style: TextStyle(color: Colors.green),
                  ),
                  TextSpan(text: ',\n'),
                  TextSpan(text: '  '),
                  TextSpan(
                    text: '"sender"',
                    style: TextStyle(color: Colors.orange),
                  ),
                  TextSpan(text: ': '),
                  TextSpan(
                    text: '"254712345678"',
                    style: TextStyle(color: Colors.green),
                  ),
                  TextSpan(text: ',\n'),
                  TextSpan(text: '  '),
                  TextSpan(
                    text: '"reference"',
                    style: TextStyle(color: Colors.orange),
                  ),
                  TextSpan(text: ': '),
                  TextSpan(
                    text: '"QK123456789"',
                    style: TextStyle(color: Colors.green),
                  ),
                  TextSpan(text: ',\n'),
                  TextSpan(text: '  '),
                  TextSpan(
                    text: '"timestamp"',
                    style: TextStyle(color: Colors.orange),
                  ),
                  TextSpan(text: ': '),
                  TextSpan(
                    text: '"2024-09-25T14:45:00Z"',
                    style: TextStyle(color: Colors.green),
                  ),
                  TextSpan(text: '\n'),
                  TextSpan(text: '}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// // ------------------------------------------------------------------------

// class JsonDataFormatEnhanced extends StatelessWidget {
//   const JsonDataFormatEnhanced({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.code, color: Colors.blue[700], size: 20),
//                 const SizedBox(width: 8),
//                 const Text(
//                   'Format des données JSON',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'Sikapay envoie ces données en JSON via POST :',
//               style: TextStyle(fontSize: 14, color: Colors.black54),
//             ),
//             const SizedBox(height: 16),
//             _buildJsonWidget(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildJsonWidget() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20.0),
//       decoration: BoxDecoration(
//         color: const Color(0xFF1E1E1E),
//         borderRadius: BorderRadius.circular(8.0),
//         border: Border.all(color: Colors.grey[800]!),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildJsonPair('operator', 'mpesa', 0),
//           _buildJsonPair('amount', 2500, 1),
//           _buildJsonPair('currency', 'KSH', 2),
//           _buildJsonPair('sender', '254712345678', 3),
//           _buildJsonPair('reference', 'QK123456789', 4),
//           _buildJsonPair('timestamp', '2024-09-25T14:45:00Z', 5, isLast: true),
//         ],
//       ),
//     );
//   }

//   Widget _buildJsonPair(
//     String key,
//     dynamic value,
//     int index, {
//     bool isLast = false,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 4.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             '  ',
//             style: TextStyle(
//               fontFamily: 'monospace',
//               color: Colors.white,
//               fontSize: 14,
//             ),
//           ),
//           Text(
//             '"$key"',
//             style: const TextStyle(
//               fontFamily: 'monospace',
//               color: Color(0xFF9CDCFE),
//               fontSize: 14,
//             ),
//           ),
//           const Text(
//             ': ',
//             style: TextStyle(
//               fontFamily: 'monospace',
//               color: Colors.white,
//               fontSize: 14,
//             ),
//           ),
//           Flexible(
//             fit: FlexFit.loose,
//             child: Text(
//               value is String ? '"$value"' : value.toString(),
//               style: TextStyle(
//                 fontFamily: 'monospace',
//                 color: value is String
//                     ? const Color(0xFFCE9178) // Orange pour les strings
//                     : const Color(0xFFB5CEA8), // Vert pour les nombres
//                 fontSize: 14,
//               ),
//             ),
//           ),
//           Text(
//             isLast ? '' : ',',
//             style: const TextStyle(
//               fontFamily: 'monospace',
//               color: Colors.white,
//               fontSize: 14,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ------------------------------------------------------------------------

// class JsonDataFormatCompact extends StatelessWidget {
//   const JsonDataFormatCompact({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Container(
//         padding: const EdgeInsets.all(16.0),
//         decoration: BoxDecoration(
//           color: Colors.black,
//           borderRadius: BorderRadius.circular(8.0),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               '''
// {
//   "operator": "mpesa",
//   "amount": 2500,
//   "currency": "KSH",
//   "sender": "254712345678",
//   "reference": "QK123456789",
//   "timestamp": "2024-09-25T14:45:00Z"
// }
// ''',
//               style: TextStyle(
//                 fontFamily: 'monospace',
//                 color: Colors.white,
//                 fontSize: 12,
//                 height: 1.4,
//               ),
//             ),
//             const SizedBox(height: 12),
//             Text(
//               'Format JSON — Données POST Sikapay',
//               style: TextStyle(fontSize: 11, color: Colors.grey[400]),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
