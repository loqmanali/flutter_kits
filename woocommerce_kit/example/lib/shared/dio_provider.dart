// spec: WOO-7
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Null lets each client make its own `Dio`, with the kit's timeouts.
final dioProvider = Provider<Dio?>((_) => null);
