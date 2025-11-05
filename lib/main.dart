import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Busca CEP',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _cepController = TextEditingController();
  String _logradouro = '';
  String _bairro = '';
  String _cidade = '';
  String _uf = '';
  bool _loading = false;
  String _errorMessage = '';
  bool _hasData = false;

  Future<void> _buscarCep() async {
    final cep = _cepController.text;
    if (cep.isEmpty) {
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = '';
      _hasData = false;
    });

    try {
      final response = await http.get(Uri.parse('https://viacep.com.br/ws/$cep/json/'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data.containsKey('erro')) {
          setState(() {
            _errorMessage = 'CEP não encontrado.';
            _loading = false;
          });
        } else {
          setState(() {
            _logradouro = data['logradouro'];
            _bairro = data['bairro'];
            _cidade = data['localidade'];
            _uf = data['uf'];
            _loading = false;
            _hasData = true;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Erro ao buscar CEP.';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao buscar CEP: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Busca CEP'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _cepController,
              decoration: const InputDecoration(
                labelText: 'CEP',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _buscarCep,
              child: const Text('Buscar'),
            ),
            const SizedBox(height: 16.0),
            if (_loading)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 8.0),
                    Text('Buscando...'),
                  ],
                ),
              ),
            if (_errorMessage.isNotEmpty)
              Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
            if (_hasData)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Logradouro: $_logradouro'),
                  Text('Bairro: $_bairro'),
                  Text('Cidade: $_cidade'),
                  Text('UF: $_uf'),
                ],
              ),
          ],
        ),
      ),
    );
  }
}