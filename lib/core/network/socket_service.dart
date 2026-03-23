import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../constants/api_endpoints.dart';
import '../../shared/services/storage_service.dart';

part 'socket_service.g.dart';

class SocketService {
  final StorageService storageService;
  io.Socket? _socket;
  bool _isConnected = false;

  final _customerEventStream = StreamController<Map<String, dynamic>>.broadcast();
  final _kitchenEventStream = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get customerEvents => _customerEventStream.stream;
  Stream<Map<String, dynamic>> get kitchenEvents => _kitchenEventStream.stream;

  SocketService(this.storageService);

  bool get isConnected => _isConnected;

  void connectCustomer(String sessionId) {
    if (_isConnected) return;
    
    _socket = io.io('${ApiEndpoints.socketUrl}/customer', io.OptionBuilder()
        .setTransports(['websocket'])
        .setQuery({'sessionId': sessionId})
        .disableAutoConnect()
        .build());
        
    _socket!.onConnect((_) {
      _isConnected = true;
      debugPrint('Customer Socket Connected');
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      debugPrint('Customer Socket Disconnected');
    });

    _socket!.onError((error) {
       _isConnected = false;
       debugPrint('Customer Socket Error: $error');
    });

    _listenForCustomerEvents();
    _socket!.connect();
  }

  void connectKitchen() {
    if (_isConnected) return;
    
    final token = storageService.getAccessToken();
    if (token == null) return;

    _socket = io.io('${ApiEndpoints.socketUrl}/kitchen', io.OptionBuilder()
        .setTransports(['websocket'])
        .setQuery({'token': token})
        .disableAutoConnect()
        .build());
        
    _socket!.onConnect((_) {
      _isConnected = true;
      debugPrint('Kitchen Socket Connected');
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      debugPrint('Kitchen Socket Disconnected');
    });

    _socket!.onError((error) {
       _isConnected = false;
       debugPrint('Kitchen Socket Error: $error');
    });

    _listenForKitchenEvents();
    _socket!.connect();
  }

  void _listenForCustomerEvents() {
    _socket?.on('status_update', (data) {
        debugPrint('Customer WebSocket Message - status_update: $data');
        _customerEventStream.add({'event': 'status_update', 'data': data});
    });
    _socket?.on('order_ready', (data) {
        debugPrint('Customer WebSocket Message - order_ready: $data');
        _customerEventStream.add({'event': 'order_ready', 'data': data});
    });
  }

  void _listenForKitchenEvents() {
    _socket?.on('new_order', (data) {
        debugPrint('Kitchen WebSocket Message - new_order: $data');
        _kitchenEventStream.add({'event': 'new_order', 'data': data});
    });
  }

  void emit(String event, dynamic data) {
    if (_isConnected && _socket != null) {
      _socket!.emit(event, data);
    }
  }

  void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
      _isConnected = false;
      debugPrint('Socket Disposed');
    }
  }
}

@Riverpod(keepAlive: true)
SocketService socketService(Ref ref) {
  final storageService = ref.watch(storageServiceProvider);
  return SocketService(storageService);
}
