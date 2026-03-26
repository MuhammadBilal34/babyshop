import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 40),
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color.fromARGB(238, 253, 199, 240), Color.fromARGB(255, 255, 255, 255)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Shop Name
          const Text(
            "Baby Shop Hub",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),

          // About
          const Text(
            "Your trusted baby products store for 25+ years. We provide quality, safety, and love in every product.",
            style: TextStyle(
              fontSize: 13,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 20),

          // Contact Info
          Row(
            children: const [
              Icon(Icons.email, color: Colors.white70, size: 16),
              SizedBox(width: 8),
              Text("support@babyshophub.com", style: TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: const [
              Icon(Icons.phone, color: Colors.white70, size: 16),
              SizedBox(width: 8),
              Text("+92 0323 6745123", style: TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 20),

          // Social Icons
          Row(
            children: const [
              FaIcon(FontAwesomeIcons.facebookF, color: Colors.white, size: 18),
              SizedBox(width: 16),
              FaIcon(FontAwesomeIcons.instagram, color: Colors.white, size: 18),
              SizedBox(width: 16),
              FaIcon(FontAwesomeIcons.twitter, color: Colors.white, size: 18),
            ],
          ),
          const SizedBox(height: 16),

          // Copyright
          const Center(
            child: Text(
              "© 2025 Baby Shop Hub. All rights reserved.",
              style: TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
