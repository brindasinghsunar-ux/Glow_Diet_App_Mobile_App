import 'package:flutter/material.dart';

import '../core/api_exception.dart';
import '../models/models.dart';
import '../services/glow_api.dart';
import '../services/token_store.dart';

class Session extends ChangeNotifier {
  Session(this.api, this.store);

  final GlowApi api;
  final TokenStore store;

  bool booting = true;
  bool busy = false;
  UserProfile? user;
  String? bootError;
  bool deferSubscription = false;

  Future<void> boot() async {
    bootError = null;
    final saved = await store.read();
    api.client.token = () => saved;
    if (saved != null) {
      try {
        user = await api.me();
      } on ApiException catch (error) {
        if (error.status == 401) {
          await store.clear();
          api.client.token = () => null;
        } else {
          bootError = error.message;
        }
      }
    }
    booting = false;
    notifyListeners();
  }

  Future<void> _keep(String token, UserProfile profile) async {
    await store.write(token);
    api.client.token = () => token;
    user = profile;
    deferSubscription = false;
    notifyListeners();
  }

  Future<void> register({required String fullName, required String email, required String password}) async {
    final result = await api.register(fullName: fullName, email: email, password: password);
    await _keep(result.token, result.user);
  }

  Future<void> login({required String email, required String password}) async {
    final result = await api.login(email: email, password: password);
    await _keep(result.token, result.user);
  }

  Future<void> refresh() async {
    user = await api.me();
    notifyListeners();
  }

  void applyProfile(UserProfile profile) {
    user = profile;
    notifyListeners();
  }

  void skipSubscription() {
    deferSubscription = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await store.clear();
    api.client.token = () => null;
    user = null;
    deferSubscription = false;
    bootError = null;
    notifyListeners();
  }
}
