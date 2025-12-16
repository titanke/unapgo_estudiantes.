import 'package:flutter/material.dart';

Widget buildInfoBox(String title, Widget value, IconData icon, Color color) {
  return Container(
    width: 100,
    height: 90,
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(height: 4),

       Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0), // Padding opcional para evitar que se pegue
          child: Text(
            title,
            textAlign: TextAlign.center, // Fuerza el centrado del texto
            maxLines: 2, // Limita a 2 líneas
            overflow: TextOverflow.ellipsis, // Corta con puntos suspensivos si se excede
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          ),
        ),
        const SizedBox(height: 2),

        DefaultTextStyle(
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
          child: value,
        ),
      ],
    ),
  );
}