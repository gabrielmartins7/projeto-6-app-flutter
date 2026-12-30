import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Avisa quando o celular ganha ou perde a rede: true = tem rede.
// Stream = vários valores ao longo do tempo. É o Observable do Angular.
//
// Ter rede não é ter internet: o Wi-Fi pode estar ligado e sem sinal lá fora.
// Por isso só usamos como dica de que vale a pena tentar de novo.
final conexaoProvider = StreamProvider<bool>(
  (ref) => Connectivity().onConnectivityChanged.map(
    (redes) => !redes.contains(ConnectivityResult.none),
  ),
);
