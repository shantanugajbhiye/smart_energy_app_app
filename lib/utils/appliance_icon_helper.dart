import 'package:flutter/material.dart';

class ApplianceIconHelper {
  /// Returns the most specific, accurate icon for an appliance based on its name.
  static IconData getIcon(String name) {
    final lower = name.toLowerCase();

    // Air Conditioners & Coolers
    if (lower.contains('ac') || lower.contains('air condition') || lower.contains('cooler')) {
      return Icons.ac_unit_rounded;
    } 
    // Fans (Ceiling Fan, Table Fan, Exhaust Fan, etc.)
    else if (lower.contains('fan')) {
      return Icons.air_rounded;
    } 
    // Heaters & Geysers & Radiators
    else if (lower.contains('heater') || lower.contains('geyser') || lower.contains('radiator') || lower.contains('heat')) {
      return Icons.whatshot_rounded;
    } 
    // Refrigerator & Fridge
    else if (lower.contains('fridge') || lower.contains('refrig') || lower.contains('freezer')) {
      return Icons.kitchen_rounded;
    } 
    // TV & Television & Screens
    else if (lower.contains('tv') || lower.contains('television')) {
      return Icons.tv_rounded;
    } 
    // Bulbs, Lights, Tube lights & Lamps
    else if (lower.contains('bulb') || lower.contains('light') || lower.contains('lamp') || lower.contains('tube')) {
      return Icons.lightbulb_outline_rounded;
    } 
    // Washing Machine, Washer, Dryer, Laundry
    else if (lower.contains('wash') || lower.contains('laundry') || lower.contains('dryer') || lower.contains('washer')) {
      return Icons.local_laundry_service_rounded;
    } 
    // Water Pump, Purifier, Water Dispenser
    else if (lower.contains('water') || lower.contains('pump') || lower.contains('purifier') || lower.contains('ro')) {
      return Icons.water_drop_rounded;
    } 
    // Computers, PCs, Laptops, Desktops
    else if (lower.contains('comp') || lower.contains('pc') || lower.contains('laptop') || lower.contains('desktop') || lower.contains('monitor')) {
      return Icons.laptop_rounded;
    } 
    // Microwave & Oven & Grill
    else if (lower.contains('micro') || lower.contains('oven') || lower.contains('grill')) {
      return Icons.microwave_rounded;
    } 
    // Stove, Induction, Cooktop, Kettle
    else if (lower.contains('cook') || lower.contains('stove') || lower.contains('induction') || lower.contains('kettle')) {
      return Icons.soup_kitchen_rounded;
    } 
    // Iron & Garment Steamer
    else if (lower.contains('iron') || lower.contains('press') || lower.contains('steamer')) {
      return Icons.iron_rounded;
    } 
    // Vacuum Cleaner & Sweeper
    else if (lower.contains('clean') || lower.contains('vacuum') || lower.contains('sweeper')) {
      return Icons.cleaning_services_rounded;
    } 
    // Router & Modem & Wifi
    else if (lower.contains('router') || lower.contains('wifi') || lower.contains('modem')) {
      return Icons.router_rounded;
    } 
    // Audio, Speaker, Soundbar
    else if (lower.contains('speaker') || lower.contains('audio') || lower.contains('sound') || lower.contains('music')) {
      return Icons.speaker_rounded;
    } 
    // Mobile Charger & Gadgets
    else if (lower.contains('charge') || lower.contains('phone') || lower.contains('mobile')) {
      return Icons.phone_android_rounded;
    }

    // Default fallback
    return Icons.power_rounded;
  }
}
