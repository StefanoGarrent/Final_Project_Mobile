import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';

class StoreStatus {
  final String status;
  final String message;
  final Color color;
  StoreStatus(
      {required this.status, required this.message, required this.color});
}

class TimeHelper {
  static final Map<String, String> timeZones = {
    'WIB': 'Asia/Jakarta',
    'WITA': 'Asia/Makassar',
    'WIT': 'Asia/Jayapura',
    'London': 'Europe/London',
  };

  static String getLiveTime(String zoneId, String format) {
    try {
      final location = tz.getLocation(zoneId);
      final now = tz.TZDateTime.now(location);
      return DateFormat(format).format(now);
    } catch (e) {
      return "--:--:--";
    }
  }

  static StoreStatus getStoreStatus(
      Map<int, List<int>> storeHours, String timezoneId) {
    try {
      final location = tz.getLocation(timezoneId);
      final nowInStoreZone = tz.TZDateTime.now(location);

      final int dayOfWeek = nowInStoreZone.weekday - 1;
      final List<int> hours = storeHours[dayOfWeek] ?? [];

      if (hours.isEmpty) {
        return StoreStatus(
            status: 'TUTUP',
            message: 'Buka hari Senin pukul ${storeHours[0]![0]}:00',
            color: Colors.red);
      }

      final int openHour = hours[0];
      final int closeHour = hours[1];
      final int currentHour = nowInStoreZone.hour;

      if (currentHour >= openHour && currentHour < closeHour) {
        return StoreStatus(
            status: 'BUKA',
            message: 'Tutup pukul $closeHour:00',
            color: Colors.green[700]!);
      } else if (currentHour < openHour) {
        return StoreStatus(
            status: 'TUTUP',
            message: 'Buka hari ini pukul $openHour:00',
            color: Colors.red);
      } else {
        final int nextDay = (dayOfWeek + 1) % 7;
        final List<int> nextDayHours = storeHours[nextDay] ?? [];
        final String dayName = DateFormat('EEEE', 'id_ID')
            .format(nowInStoreZone.add(const Duration(days: 1)));

        if (nextDayHours.isEmpty) {
          return StoreStatus(
              status: 'TUTUP',
              message: 'Buka hari Senin pukul ${storeHours[0]![0]}:00',
              color: Colors.red);
        } else {
          return StoreStatus(
              status: 'TUTUP',
              message: 'Buka $dayName pukul ${nextDayHours[0]}:00',
              color: Colors.red);
        }
      }
    } catch (e) {
      return StoreStatus(
          status: 'Error',
          message: 'Gagal memuat status',
          color: Colors.grey);
    }
  }
}
