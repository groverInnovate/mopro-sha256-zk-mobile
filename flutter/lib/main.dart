import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:mopro_flutter/mopro_flutter.dart';
import 'package:crypto/crypto.dart';

import 'wallet_connect_service.dart';

// Global navigator key for the app
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mopro Wallet Connect Noir',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Uint8List? _proofResult;
  bool? _localValid;
  Exception? _error;
  bool _walletConnected = false;
  bool _isInitializing = true;
  bool isProving = false;
  final _moproFlutterPlugin = MoproFlutter();
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeWalletConnect();
    });
  }

  Future<void> _initializeWalletConnect() async {
    try {
      await WalletConnectService.initialize(context);
      WalletConnectService.addListener(_onWalletConnectionChanged);
      if (mounted) {
        setState(() {
          _walletConnected = WalletConnectService.isConnected;
          _isInitializing = false;
        });
      }
    } catch (e) {
      setState(() => _isInitializing = false);
    }
  }

  void _onWalletConnectionChanged() {
    if (mounted) {
      setState(() {
        _walletConnected = WalletConnectService.isConnected;
      });
    }
  }

  @override
  void dispose() {
    WalletConnectService.removeListener(_onWalletConnectionChanged);
    WalletConnectService.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Widget _buildWalletSection() {
    if (_isInitializing) {
      return const Center(child: CircularProgressIndicator());
    }
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Wallet Connection',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            if (_walletConnected)
              Column(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 32),
                  const SizedBox(height: 8),
                  const Text('Wallet Connected'),
                  const SizedBox(height: 4),
                  Text(
                    'Address: ${WalletConnectService.connectedAddress ?? 'Unknown'}',
                    style: const TextStyle(
                        fontSize: 12, fontFamily: 'monospace'),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Network: ${WalletConnectService.connectedChainName ?? 'Unknown'}',
                    style: const TextStyle(fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _disconnectWallet,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white),
                    child: const Text('Disconnect'),
                  ),
                ],
              )
            else
              Column(
                children: [
                  const Icon(Icons.wallet, color: Colors.orange, size: 32),
                  const SizedBox(height: 8),
                  const Text('No Wallet Connected'),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _connectWallet,
                    icon: const Icon(Icons.account_balance_wallet),
                    label: const Text('Connect Wallet'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProofSection() {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('SHA-256 ZK Proof',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            TextFormField(
              controller: _messageController,
              decoration: const InputDecoration(
                  labelText: "Message (will be zero-padded to 64 bytes)",
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: isProving ? null : _generateSha256Proof,
              child: isProving
                  ? const CircularProgressIndicator()
                  : const Text("Generate SHA-256 Proof"),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: (_proofResult == null || isProving) ? null : _verifySha256Proof,
              child: const Text("Verify SHA-256 Proof"),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(
                "Error: $_error",
                style: const TextStyle(color: Colors.red),
              ),
            ],
            if (_proofResult != null) ...[
              const SizedBox(height: 16),
              Text('Proof Generated (${_proofResult!.length} bytes)'),
              if (_localValid != null)
                Text('Verification: ${_localValid! ? "VALID" : "INVALID"}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _localValid! ? Colors.green : Colors.red,
                    )),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _generateSha256Proof() async {
    setState(() {
      _error = null;
      isProving = true;
    });
    try {
      final inputText = _messageController.text;
      // Pad or trim message to exactly 64 bytes
      var bytes = utf8.encode(inputText);
      if (bytes.length > 64) bytes = bytes.sublist(0, 64);
      List<int> padded = List<int>.from(bytes)..addAll(List.filled(64 - bytes.length, 0));
      final msgBytes = Uint8List.fromList(padded);
      // Compute expected hash for zk circuit using Dart
      final digest = sha256.convert(msgBytes);
      final expectedBytes = Uint8List.fromList(digest.bytes);

      // Generate SHA-256 proof using the dedicated method
      final proof = await _moproFlutterPlugin.proveSha256(msgBytes, expectedBytes);

      setState(() {
        _proofResult = proof;
        _localValid = null;
        isProving = false;
      });
    } catch (e) {
      setState(() {
        _error = Exception(e.toString());
        isProving = false;
      });
    }
  }

  Future<void> _verifySha256Proof() async {
    setState(() {
      _error = null;
      isProving = true;
    });
    try {
      final inputText = _messageController.text;
      var bytes = utf8.encode(inputText);
      if (bytes.length > 64) bytes = bytes.sublist(0, 64);
      List<int> padded = List<int>.from(bytes)..addAll(List.filled(64 - bytes.length, 0));
      final msgBytes = Uint8List.fromList(padded);

      // Verify SHA-256 proof using the dedicated method
      final result = await _moproFlutterPlugin.verifySha256(msgBytes, _proofResult!);
      setState(() {
        _localValid = result;
        isProving = false;
      });
    } catch (e) {
      setState(() {
        _error = Exception(e.toString());
        isProving = false;
      });
    }
  }

  Future<void> _connectWallet() async {
    try {
      await WalletConnectService.connect();
    } catch (e) {
      // (handle error as before)
    }
  }

  Future<void> _disconnectWallet() async {
    try {
      await WalletConnectService.disconnect();
    } catch (e) {
      // (handle error as before)
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mopro Wallet Connect Noir'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_walletConnected)
            Container(
              margin: const EdgeInsets.only(right: 16),
              child: const Icon(Icons.circle, color: Colors.green, size: 12),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildWalletSection(),
            _buildProofSection(),
          ],
        ),
      ),
    );
  }
}
