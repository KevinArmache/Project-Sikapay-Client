import 'package:getwidget/getwidget.dart';
import 'package:flutter/material.dart';

class HowItWorks extends StatelessWidget {
  final String title;
  final String subtitle;
  final String number;

  const HowItWorks({
    super.key,
    required this.title,
    required this.subtitle,
    required this.number,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GFListTile(
          avatar: GFAvatar(
            backgroundColor: Colors.black,
            child: Text(
              number, // ici on enlève le const
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          titleText: title,
          subTitleText: subtitle,
        ),
      ],
    );
  }
}
