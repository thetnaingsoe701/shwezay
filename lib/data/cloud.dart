import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// The one email that may use the admin panel (must be verified).
const adminEmail = 'thetnaingsoe701@gmail.com';

/// Firebase access. [enabled] is set in main() when Firebase starts (Android app).
/// The web preview and tests keep it off and use the demo data instead.
class Cloud {
  static bool enabled = false;
  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore get db => FirebaseFirestore.instance;
  static User? get user => enabled ? auth.currentUser : null;

  /// 09xxxxxxxx -> +959xxxxxxxx; numbers that start with + stay as they are.
  /// Hidden email-style login name for phone + password accounts, e.g. 959450123456@phone.zaeelink.app.
  static String phoneLogin(String phone) => '${e164(phone).substring(1)}@phone.zaeelink.app';

  static String e164(String phone) {
    final v = phone.replaceAll(RegExp(r'[\s\-().]'), '');
    if (v.startsWith('+')) return v;
    if (v.startsWith('0')) return '+95${v.substring(1)}';
    return '+$v';
  }
}

/// JSON with sorted keys, so the same data always gives the same text.
String canonical(Object? v) {
  Object? sort(Object? x) {
    if (x is Map) {
      final keys = x.keys.map((k) => '$k').toList()..sort();
      return {for (final k in keys) k: sort(x[k])};
    }
    if (x is List) return x.map(sort).toList();
    return x;
  }

  return jsonEncode(sort(v));
}

/// Keeps local lists and Firestore collections the same.
/// Listeners replace a collection's local copy; [push] writes only documents that changed.
class Sync {
  final void Function(String coll, Map<String, Map<String, dynamic>> docs) onData;
  Sync(this.onData);

  final _subs = <StreamSubscription>[];
  final _known = <String, Map<String, String>>{}; // coll -> id -> canonical json
  final _last = <String, Set<String>>{}; // coll -> ids this device pushed last time
  final _watched = <String>{}; // collections with a listener
  final _ready = <String>{}; // ...that have delivered their first snapshot

  /// True once every listener has delivered data at least once.
  bool get ready => _ready.length == _watched.length;

  void listen(String coll, Query<Map<String, dynamic>> q) {
    _watched.add(coll);
    _subs.add(
      q.snapshots().listen((snap) {
        final docs = {for (final d in snap.docs) d.id: d.data()};
        _known[coll] = {for (final e in docs.entries) e.key: canonical(e.value)};
        _ready.add(coll);
        onData(coll, docs);
      }, onError: (Object e) => debugPrint('listen $coll: $e')),
    );
  }

  void listenDoc(String coll, String id) {
    _watched.add(coll);
    _subs.add(
      Cloud.db.collection(coll).doc(id).snapshots().listen((d) {
        final docs = {if (d.exists) d.id: d.data()!};
        _ready.add(coll);
        _known.putIfAbsent(coll, () => {});
        if (d.exists) {
          _known[coll]![id] = canonical(d.data());
        } else {
          _known[coll]!.remove(id);
        }
        onData(coll, docs);
      }, onError: (Object e) => debugPrint('listen $coll/$id: $e')),
    );
  }

  /// Writes changed documents, and deletes the ones this device wrote before that are now gone.
  /// [current] is coll -> id -> data, holding only the documents this user may write.
  void push(Map<String, Map<String, Map<String, dynamic>>> current) {
    for (final c in current.entries) {
      // Never write a watched collection before its first snapshot: local data may be stale.
      if (_watched.contains(c.key) && !_ready.contains(c.key)) continue;
      final known = _known.putIfAbsent(c.key, () => {});
      final col = Cloud.db.collection(c.key);
      for (final d in c.value.entries) {
        final text = canonical(d.value);
        if (known[d.key] == text) continue;
        known[d.key] = text;
        col.doc(d.key).set(d.value).catchError((Object e) => debugPrint('write ${c.key}/${d.key}: $e'));
      }
      for (final id in (_last[c.key] ?? <String>{}).where((id) => !c.value.containsKey(id))) {
        known.remove(id);
        col.doc(id).delete().catchError((Object e) => debugPrint('delete ${c.key}/$id: $e'));
      }
      _last[c.key] = c.value.keys.toSet();
    }
  }

  void stop() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _known.clear();
    _last.clear();
    _watched.clear();
    _ready.clear();
  }
}
