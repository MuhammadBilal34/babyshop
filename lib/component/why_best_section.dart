import 'package:flutter/material.dart';

class WhyWeAreBestSection extends StatelessWidget {
  const WhyWeAreBestSection({super.key});

  @override
  Widget build(BuildContext context) {
    final features = [
      {
        'icon': Icons.price_check,
        'title': 'Lowest Prices Guaranteed',
        'desc':
            'We match any USA-based price on identical in-stock products.',
      },
      {
        'icon': Icons.local_shipping,
        'title': 'Same Day Dispatch',
        'desc':
            'Order before 3 PM to get your baby items dispatched the same day.',
      },
      {
        'icon': Icons.cached,
        'title': 'Easy Delivery Changes',
        'desc':
            'Changed your mind? We’ll rearrange your delivery hassle-free.',
      },
      {
        'icon': Icons.store,
        'title': '25+ Years Experience',
        'desc':
            'Established in 1996, now operating 12 showrooms across the USA.',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        const Text(
          "Why We Are Best In The Market",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 50, 50, 51),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Baby Shop Hub has been trusted by families for over 25 years. Here’s why our customers love us:",
          style: TextStyle(fontSize: 14, color: Colors.black),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: features.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final item = features[index];
              return Container(
                width: 240,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color.fromARGB(239, 89, 90, 90),
                      Color.fromARGB(255, 117, 120, 122),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(2, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 26,
                      child: Icon(
                        item['icon'] as IconData,
                        size: 28,
                        color:  const Color.fromARGB(238, 240, 86, 175),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      item['title'] as String,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Text(
                        item['desc'] as String,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
