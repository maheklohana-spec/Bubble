import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/services/platform.dart';

typedef RowData = Map<String, dynamic>;

class SafetyRepository {
  final String account = scope;
  String get contactsKey => 'contacts_$account';
  Future<List<RowData>> contacts() async => List<RowData>.from(
    jsonDecode(await secure.read(key: contactsKey) ?? '[]'),
  );
  Future<void> save(List<RowData> contacts) =>
      secure.write(key: contactsKey, value: jsonEncode(contacts));
  Future<List<RowData>> rows(String table) async =>
      await cloud!.from(table).select();
  Future<void> request(String id) async {
    await cloud!.from('pairs').insert({'recipient': id});
  }

  Future<void> accept(String id) async {
    await cloud!
        .from('pairs')
        .update({'accepted': true})
        .eq('id', id)
        .select()
        .single();
  }

  Future<void> remove(String table, String id) async {
    await cloud!.from(table).delete().eq('id', id).select().single();
  }

  Future<void> acknowledge(String id) async {
    await cloud!.rpc('ack_notice', params: {'n': id});
  }

  Future<RowData> start(
    String pair,
    String kind,
    DateTime end,
    String destination,
  ) async {
    return await cloud!
        .from('journeys')
        .insert({
          'pair_id': pair,
          'kind': kind,
          'expires_at': end.toUtc().toIso8601String(),
          'destination': destination.isEmpty ? null : destination,
        })
        .select()
        .single();
  }

  Future<void> position(String id, Position? point) async {
    await cloud!
        .from('journeys')
        .update({'lat': point?.latitude, 'lng': point?.longitude})
        .eq('id', id)
        .select()
        .single();
  }

  Future<Database> get store => openDatabase(
    'bubble_clock_$account.db',
    version: 1,
    onCreate: (db, version) => db.execute(
      'create table clock (id integer primary key, due integer not null)',
    ),
  );
  Future<void> setClock(DateTime? due) async {
    final db = await store;
    if (due == null) {
      await db.delete('clock');
      return;
    }
    await db.insert('clock', {
      'id': 1,
      'due': due.millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<DateTime?> clock() async {
    final rows = await (await store).query('clock');
    return rows.isEmpty
        ? null
        : DateTime.fromMillisecondsSinceEpoch(rows.first['due'] as int);
  }
}

class SosService {
  static Future<Position> locate() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (![
      LocationPermission.whileInUse,
      LocationPermission.always,
    ].contains(permission)) {
      throw StateError('No permission');
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  static Uri draft(String phone, String text) {
    if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(phone)) {
      throw const FormatException();
    }
    return Uri(
      scheme: 'sms',
      path: phone,
      query: 'body=${Uri.encodeComponent(text)}',
    );
  }

  static String coordinates(Position p) =>
      'https://maps.google.com/?q=${p.latitude},${p.longitude}';
}
