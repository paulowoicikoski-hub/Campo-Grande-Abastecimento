import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const CampoGrandeApp());
}

class CampoGrandeApp extends StatelessWidget {
  const CampoGrandeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Campo Grande Diesel',
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
      ),
      home: const TelaInicial(),
    );
  }
}

class TelaInicial extends StatefulWidget {
  const TelaInicial({super.key});

  @override
  State<TelaInicial> createState() => _TelaInicialState();
}

class _TelaInicialState extends State<TelaInicial> {
  final maquina = TextEditingController();
  final operador = TextEditingController();
  final litros = TextEditingController();
  final horimetro = TextEditingController();

  String tanque = 'Tanque principal';
  final List<String> registros = [];

  void salvar() {
    final quantidade = double.tryParse(
      litros.text.replaceAll(',', '.'),
    );
    final leitura = double.tryParse(
      horimetro.text.replaceAll(',', '.'),
    );

    if (maquina.text.trim().isEmpty ||
        operador.text.trim().isEmpty ||
        quantidade == null ||
        !quantidade.isFinite ||
        quantidade <= 0 ||
        leitura == null ||
        !leitura.isFinite ||
        leitura < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha todos os campos corretamente'),
        ),
      );
      return;
    }

    setState(() {
      registros.insert(
        0,
        '${maquina.text} - $quantidade L\n'
        'Operador: ${operador.text}\n'
        'Horimetro/KM: $leitura\n'
        '$tanque\n${DateTime.now()}',
      );

      maquina.clear();
      litros.clear();
      horimetro.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Abastecimento registrado!'),
      ),
    );
  }

  Widget campo(
    String titulo,
    TextEditingController controle, {
    bool numero = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controle,
        keyboardType: numero
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: titulo,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    maquina.dispose();
    operador.dispose();
    litros.dispose();
    horimetro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade900,
        foregroundColor: Colors.white,
        title: const Text('Campo Grande Diesel'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(
            Icons.local_gas_station,
            size: 65,
            color: Colors.green,
          ),
          const SizedBox(height: 16),
          const Text(
            'Novo abastecimento',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          campo('Nome do operador', operador),
          campo('Numero da maquina', maquina),
          campo('Horimetro ou KM', horimetro, numero: true),
          campo('Quantidade de diesel (L)', litros, numero: true),
          DropdownButtonFormField<String>(
            value: tanque,
            decoration: const InputDecoration(
              labelText: 'Origem do diesel',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Tanque principal',
                child: Text('Tanque principal'),
              ),
              DropdownMenuItem(
                value: 'Comboio',
                child: Text('Comboio'),
              ),
            ],
            onChanged: (valor) {
              if (valor != null) {
                setState(() => tanque = valor);
              }
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: salvar,
            icon: const Icon(Icons.save),
            label: const Text('SALVAR ABASTECIMENTO'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade900,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 55),
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Historico de abastecimentos',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          ...registros.map(
            (registro) => Card(
              child: ListTile(
                leading: const Icon(Icons.local_gas_station),
                title: Text(registro),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
