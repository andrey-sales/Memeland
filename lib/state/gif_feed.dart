import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../api/gif_list_request.dart';
import '../api/random_id_function.dart';
import '../api/search_function.dart';
import '../api/user_id_request.dart';
import '../models/gif.dart';

class GifFeed extends ChangeNotifier {
  GifFeed({http.Client? client, Random? random})
    : _client = client ?? http.Client(),
      _random = random ?? Random();

  static const pageSize = 24;
  static const _homeQuery = 'memes';
  static const _homeRange = 400;

  final http.Client _client;
  final Random _random;
  final List<Gif> _gifs = [];
  final Set<String> _seen = {};

  String _query = '';
  String _userId = '';
  int _offset = 0;
  int _session = 0;
  bool _loading = false;
  bool _failed = false;
  bool _finished = false;
  bool _disposed = false;

  List<Gif> get gifs => List.unmodifiable(_gifs);
  String get query => _query;
  bool get loading => _loading;
  bool get failed => _failed;
  bool get finished => _finished;

  Future<void> start() async {
    _loading = true;
    try {
      _userId = await UserIdRequest(_client).send(const RandomIdFunction());
    } catch (_) {
      _userId = '';
    }
    if (_session == 0) await refresh();
  }

  Future<void> search(String text) {
    _query = text.trim();
    _gifs.clear();
    return refresh();
  }

  Future<void> refresh() {
    _session++;
    _offset = _query.isEmpty ? _random.nextInt(_homeRange) : 0;
    _finished = false;
    return _load(replace: true);
  }

  Future<void> loadMore() async {
    if (_loading || _finished || _failed) return;
    await _load();
  }

  Future<void> retry() => _gifs.isEmpty ? refresh() : _load();

  Future<void> _load({bool replace = false}) async {
    final session = _session;
    _loading = true;
    _failed = false;
    _notify();
    try {
      final page = await GifListRequest(_client).send(
        SearchFunction(
          query: _query.isEmpty ? _homeQuery : _query,
          offset: _offset,
          limit: pageSize,
          userId: _userId,
        ),
      );
      if (session != _session) return;
      if (replace) _gifs.clear();
      final known = _gifs.map((gif) => gif.id).toSet();
      final fresh = page.where((gif) => known.add(gif.id)).toList();
      _gifs.addAll(fresh);
      _offset += pageSize;
      _finished = fresh.isEmpty;
    } catch (_) {
      if (session != _session) return;
      _failed = true;
    }
    _loading = false;
    _notify();
  }

  Future<void> markSeen(Gif gif) async {
    final url = gif.seenUrl;
    if (url == null || !_seen.add(gif.id)) return;
    final uri = Uri.parse(url);
    try {
      await _client.get(
        uri.replace(
          queryParameters: {
            ...uri.queryParameters,
            'ts': '${DateTime.now().millisecondsSinceEpoch}',
            if (_userId.isNotEmpty) 'random_id': _userId,
          },
        ),
      );
    } catch (_) {
      _seen.remove(gif.id);
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _client.close();
    super.dispose();
  }
}
