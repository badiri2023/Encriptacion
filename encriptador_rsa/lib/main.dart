import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:pointycastle/asymmetric/api.dart' as rsa;

void main() {
  runApp(const EncriptadorApp());
}

class EncriptadorApp extends StatelessWidget {
  const EncriptadorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Encriptació RSA',
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const PantallaPrincipal(),
    );
  }
}

// contenedor principal
class PantallaPrincipal extends StatelessWidget {
  const PantallaPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eina d\'Encriptació i Publicació', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue.shade100,
      ),
      body: const Row(
        children: [
          Expanded(
            child: VistaEncriptar(),
          ),
          VerticalDivider(width: 20, thickness: 2),
          Expanded(
            child: VistaDesencriptar(),
          ),
        ],
      ),
    );
  }
}

// Vista encriptar

class VistaEncriptar extends StatefulWidget {
  const VistaEncriptar({super.key});

  @override
  State<VistaEncriptar> createState() => _VistaEncriptarState();
}

class _VistaEncriptarState extends State<VistaEncriptar> {
  String clauPublicaPath = '';
  String arxiuAEncriptarPath = '';

  Future<void> seleccionarArxiu(Function(String) onSeleccionat) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      setState(() {
        onSeleccionat(result.files.single.path!);
      });
    }
  }

  void encriptar() {
    if (clauPublicaPath.isEmpty || arxiuAEncriptarPath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Siusplau, selecciona la clau pública i l\'arxiu.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      final clauString = File(clauPublicaPath).readAsStringSync();
      final parser = enc.RSAKeyParser();
      final clauPublica = parser.parse(clauString) as rsa.RSAPublicKey;

      final encriptador = enc.Encrypter(enc.RSA(publicKey: clauPublica));

      final textOriginal = File(arxiuAEncriptarPath).readAsStringSync();
      final textEncriptat = encriptador.encrypt(textOriginal);
      
      final rutaGuardado = '$arxiuAEncriptarPath.enc';
      File(rutaGuardado).writeAsBytesSync(textEncriptat.bytes);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Arxiu encriptat correctament!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al encriptar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Encriptar Arxiu', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const Divider(height: 30, thickness: 2),
          
          const Text('Clau pública (RSA):', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: clauPublicaPath),
                  readOnly: true,
                  decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => seleccionarArxiu((path) => clauPublicaPath = path),
                icon: const Icon(Icons.folder),
                label: const Text('Selecciona...'),
              )
            ],
          ),
          const SizedBox(height: 24),

          const Text('Arxiu a encriptar:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: arxiuAEncriptarPath),
                  readOnly: true,
                  decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => seleccionarArxiu((path) => arxiuAEncriptarPath = path),
                icon: const Icon(Icons.file_open),
                label: const Text('Navega...'),
              )
            ],
          ),
          
          const Spacer(),
          Center(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20)),
              onPressed: encriptar,
              icon: const Icon(Icons.lock),
              label: const Text('Encripta Arxiu', style: TextStyle(fontSize: 16)),
            ),
          )
        ],
      ),
    );
  }
}

// Vista desencriptar 
class VistaDesencriptar extends StatefulWidget {
  const VistaDesencriptar({super.key});

  @override
  State<VistaDesencriptar> createState() => _VistaDesencriptarState();
}

class _VistaDesencriptarState extends State<VistaDesencriptar> {
  String clauPrivadaPath = '~/.ssh/id_rsa'; 
  String arxiuXifratPath = '';
  String arxiuDesxifratPath = '';

  Future<void> seleccionarArxiu(Function(String) onSeleccionat) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      setState(() {
        onSeleccionat(result.files.single.path!);
      });
    }
  }

  // funcion desencriptacion
  void desencriptar() {
    if (clauPrivadaPath.isEmpty || arxiuXifratPath.isEmpty || arxiuDesxifratPath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Siusplau, omple tots els camps.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      final clauString = File(clauPrivadaPath).readAsStringSync();
      final parser = enc.RSAKeyParser();
      final clauPrivada = parser.parse(clauString) as rsa.RSAPrivateKey;

      final encriptador = enc.Encrypter(enc.RSA(privateKey: clauPrivada));

      final bytesXifrats = File(arxiuXifratPath).readAsBytesSync();

      final textDesxifrat = encriptador.decrypt(enc.Encrypted(bytesXifrats));
      
      File(arxiuDesxifratPath).writeAsStringSync(textDesxifrat);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Arxiu desencriptat correctament!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al desencriptar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Desencriptar Arxiu', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const Divider(height: 30, thickness: 2),
          
          const Text('Clau privada (RSA):', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: clauPrivadaPath),
                  onChanged: (val) => clauPrivadaPath = val,
                  decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => seleccionarArxiu((path) => clauPrivadaPath = path),
                icon: const Icon(Icons.key),
                label: const Text('Selecciona...'),
              )
            ],
          ),
          const SizedBox(height: 16),

          const Text('Arxiu xifrat:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: arxiuXifratPath),
                  readOnly: true,
                  decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => seleccionarArxiu((path) => arxiuXifratPath = path),
                icon: const Icon(Icons.file_present),
                label: const Text('Navega...'),
              )
            ],
          ),
          const SizedBox(height: 16),

          const Text('Arxiu desxifrat (Destí):', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: arxiuDesxifratPath),
                  onChanged: (val) => arxiuDesxifratPath = val,
                  decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => seleccionarArxiu((path) => arxiuDesxifratPath = path),
                icon: const Icon(Icons.save),
                label: const Text('Navega...'),
              )
            ],
          ),
          
          const Spacer(),
          Center(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20)),
              onPressed: desencriptar,
              icon: const Icon(Icons.lock_open),
              label: const Text('Desencripta Arxiu', style: TextStyle(fontSize: 16)),
            ),
          )
        ],
      ),
    );
  }
}