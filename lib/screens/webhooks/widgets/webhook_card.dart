import 'package:flutter/material.dart';
import 'package:myapp/utils/app_spacing.dart';
import 'package:getwidget/getwidget.dart';

class MyWebhookCard extends StatelessWidget {
  final String label;
  final bool status;
  final String endpoint;
  final String operator;
  final String? updateAt;

  const MyWebhookCard({
    super.key,
    required this.label,
    required this.status,
    required this.endpoint,
    required this.operator,
    this.updateAt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                ),
                // Text(status ? "Actif" : "Inatif"),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(18.0)),
                    // border: Border.all(width: 2),
                    color: Colors.black,
                  ),
                  // color: Colors.red,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(12.0, 4.0, 12.0, 4.0),
                    child: Text(
                      status ? "Actif" : "Inatif",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Text(operator, style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            AppSpacing.medium,
            Text(endpoint, style: TextStyle(fontWeight: FontWeight.bold)),
            AppSpacing.medium,
            Text(updateAt ?? ''),
            AppSpacing.medium,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                GFToggle(
                  onChanged: (val) {},
                  value: true,
                  enabledThumbColor: Colors.black,
                  enabledTrackColor: Colors.grey,
                  disabledThumbColor: Colors.white,
                  boxShape: BoxShape.rectangle,
                ),
                ElevatedButton(
                  onPressed: () {
                    // Votre action de suppression ici
                    // print("Élément supprimé");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                    padding: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 0.0),
                    // elevation: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [Icon(Icons.delete_outline, size: 24)],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
