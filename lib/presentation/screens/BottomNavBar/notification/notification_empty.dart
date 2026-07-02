import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NotificationEmpty extends StatelessWidget {
  const NotificationEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xffF4F7F8),
              borderRadius: BorderRadius.circular(100),
            ),
            child: SvgPicture.asset(
              "assets/icons/ic_notification.svg",
              height: 40,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Notifications Empty!",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "You haven’t any notifications at the moment, we’ll notify you",
              textAlign: TextAlign.center,
            ),
          )
        ],
      ),
    );
  }
}
