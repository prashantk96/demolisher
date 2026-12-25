import 'package:flutter/material.dart';
import '../core/constants.dart';

class WorldDefinition {
  const WorldDefinition({
    required this.id,
    required this.index,
    required this.name,
    required this.subtitle,
    required this.chapterTitle,
    required this.clientOrg,
    required this.chapterStory,
    required this.requiredStars,
    required this.timeOfDay,
    required this.weather,
    required this.primaryColor,
    required this.groundColor,
    required this.skyTop,
    required this.skyBottom,
  });

  final String id;
  final int index;
  final String name;
  final String subtitle;
  final String chapterTitle;
  final String clientOrg;
  final String chapterStory;
  final int requiredStars;
  final TimeOfDayMode timeOfDay;
  final String weather; // 'clear', 'dusty', 'rain', 'fog'
  final Color primaryColor;
  final Color groundColor;
  final Color skyTop;
  final Color skyBottom;
}

class WorldCatalog {
  WorldCatalog._();

  static const List<WorldDefinition> worlds = [
    WorldDefinition(
      id: 'suburb',
      index: 0,
      name: 'Residential Suburb',
      subtitle: 'Old houses, garages, boundary walls & small shops',
      chapterTitle: 'Chapter 1: First Keys',
      clientOrg: 'Oakwood Civic Renewal',
      chapterStory:
          'You inherited a worn hydraulic excavator and a single pickup crew. Start by clearing unsafe flood-damaged homes and vacant shops so Oakwood can build clinics, parks, and starter housing.',
      requiredStars: 0,
      timeOfDay: TimeOfDayMode.day,
      weather: 'clear',
      primaryColor: Color(0xFF4F87B3),
      groundColor: Color(0xFF4A4E47),
      skyTop: Color(0xFF285F94),
      skyBottom: Color(0xFF9AC5E0),
    ),
    WorldDefinition(
      id: 'industrial',
      index: 1,
      name: 'Abandoned Industrial',
      subtitle: 'Factories, warehouses, storage sheds & steel frames',
      chapterTitle: 'Chapter 2: Rust Belt Reclamation',
      clientOrg: 'Ironworks Redevelopment Trust',
      chapterStory:
          'With your reputation growing, the city tapped your crew to dismantle derelict steel mills and leaking storage sheds—salvaging high-value scrap to clear room for clean-energy manufacturing.',
      requiredStars: 12,
      timeOfDay: TimeOfDayMode.evening,
      weather: 'dusty',
      primaryColor: Color(0xFFC27248),
      groundColor: Color(0xFF3E3B37),
      skyTop: Color(0xFF382C52),
      skyBottom: Color(0xFFD9844E),
    ),
    WorldDefinition(
      id: 'urban',
      index: 2,
      name: 'Urban Redevelopment',
      subtitle: 'Apartment blocks, commercial towers & parking decks',
      chapterTitle: 'Chapter 3: Skyline Surgery',
      clientOrg: 'Metro Transit & Housing Authority',
      chapterStory:
          'Downtown cannot wait. Every block here sits inches from active offices and live transit lines—bring down aging towers cleanly with controlled C4 blasts and surgical wrecking-ball precision.',
      requiredStars: 30,
      timeOfDay: TimeOfDayMode.day,
      weather: 'clear',
      primaryColor: Color(0xFF5D768E),
      groundColor: Color(0xFF363A42),
      skyTop: Color(0xFF24496D),
      skyBottom: Color(0xFF8AA8BE),
    ),
    WorldDefinition(
      id: 'mountain',
      index: 3,
      name: 'Mountain Zone',
      subtitle: 'Uneven terrain, old tunnels & abandoned outposts',
      chapterTitle: 'Chapter 4: High-Altitude Clearout',
      clientOrg: 'Alpine Corridor Commission',
      chapterStory:
          'Cracking ridge outposts and abandoned quarry depots threaten the new mountain freight line. Operate through fog and tight cliffside pads where every drop counts.',
      requiredStars: 52,
      timeOfDay: TimeOfDayMode.evening,
      weather: 'fog',
      primaryColor: Color(0xFF6B7F73),
      groundColor: Color(0xFF4C4942),
      skyTop: Color(0xFF2A3B48),
      skyBottom: Color(0xFFB59F8A),
    ),
    WorldDefinition(
      id: 'mega',
      index: 4,
      name: 'Mega Contracts',
      subtitle: 'Massive industrial complexes, stadiums & silos',
      chapterTitle: 'Chapter 5: Night Ops Titans',
      clientOrg: 'Apex Port & Infrastructure Group',
      chapterStory:
          'Only top contractors get cleared for floodlit night-shift takedowns. Decommission colossal port terminals, silos, and stadium frames before dawn reopens shipping lanes.',
      requiredStars: 80,
      timeOfDay: TimeOfDayMode.night,
      weather: 'clear',
      primaryColor: Color(0xFFF59E0B),
      groundColor: Color(0xFF2B2F36),
      skyTop: Color(0xFF0A111F),
      skyBottom: Color(0xFF1F2E48),
    ),
    WorldDefinition(
      id: 'disaster',
      index: 5,
      name: 'Disaster Cleanup',
      subtitle: 'Damaged buildings, blocked roads & heavy rubble piles',
      chapterTitle: 'Chapter 6: After the Storm',
      clientOrg: 'Civil Disaster Response Unit',
      chapterStory:
          'A severe coastal storm buckled half the district overnight. Under heavy rain, collapse unstable ruins safely and clear blocked arteries so emergency crews can rebuild.',
      requiredStars: 110,
      timeOfDay: TimeOfDayMode.evening,
      weather: 'rain',
      primaryColor: Color(0xFF64748B),
      groundColor: Color(0xFF323230),
      skyTop: Color(0xFF18202B),
      skyBottom: Color(0xFF4B5563),
    ),
  ];

  static WorldDefinition byId(String id) =>
      worlds.firstWhere((w) => w.id == id, orElse: () => worlds.first);
}
