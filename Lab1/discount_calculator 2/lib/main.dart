import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator de reducere',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B5BD6)),
        scaffoldBackgroundColor: const Color(0xFFF4F5FB),
      ),
      home: const DiscountCalculatorPage(),
    );
  }
}

class DiscountCalculatorPage extends StatefulWidget {
  const DiscountCalculatorPage({super.key});

  @override
  State<DiscountCalculatorPage> createState() => _DiscountCalculatorPageState();
}

class _DiscountCalculatorPageState extends State<DiscountCalculatorPage> {
  static const Color _primary = Color(0xFF5B5BD6);
  static const Color _fieldColor = Color(0xFFF1F2FA);

  // Cele 2 TextField-uri
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _percentController = TextEditingController();

  // DropdownButton: moneda
  final List<String> _currencies = ['lei', 'EUR', 'USD'];
  String _currency = 'lei';

  // Procente rapide
  final List<int> _quickPercents = [5, 10, 15, 20, 30, 50];

  // Rezultate
  double? _initialPrice;
  double? _percentUsed;
  double? _discountValue;
  double? _finalPrice;
  String? _error;

  double? _parse(String text) {
    return double.tryParse(text.trim().replaceAll(',', '.'));
  }

  // Eveniment: apasarea butonului "Calculeaza"
  void _calculate() {
    FocusScope.of(context).unfocus();

    final double? price = _parse(_priceController.text);
    final double? percent = _parse(_percentController.text);

    if (price == null || price <= 0) {
      setState(() {
        _error = 'Introdu un preț inițial valid (mai mare ca 0).';
        _discountValue = null;
        _finalPrice = null;
      });
      return;
    }

    if (percent == null || percent < 0 || percent > 100) {
      setState(() {
        _error = 'Introdu un procent valid (între 0 și 100).';
        _discountValue = null;
        _finalPrice = null;
      });
      return;
    }

    final double discount = price * percent / 100;

    setState(() {
      _error = null;
      _initialPrice = price;
      _percentUsed = percent;
      _discountValue = discount;
      _finalPrice = price - discount;
    });
  }

  // Eveniment: apasarea butonului "Resetează"
  void _reset() {
    FocusScope.of(context).unfocus();
    setState(() {
      _priceController.clear();
      _percentController.clear();
      _currency = 'lei';
      _initialPrice = null;
      _percentUsed = null;
      _discountValue = null;
      _finalPrice = null;
      _error = null;
    });
  }

  @override
  void dispose() {
    _priceController.dispose();
    _percentController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    String? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixText: suffix,
      filled: true,
      fillColor: _fieldColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _primary, width: 2),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.of(context).padding.top + 24,
        24,
        32,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5B5BD6), Color(0xFF8E54E9)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.local_offer_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Calculator de reducere',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Află rapid cât economisești',
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Card(
      margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Datele produsului',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // TextField 1: pret initial
            TextField(
              controller: _priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: _fieldDecoration(
                label: 'Preț inițial',
                icon: Icons.sell_outlined,
                suffix: _currency,
              ),
            ),
            const SizedBox(height: 14),

            // DropdownButton: moneda
            InputDecorator(
              decoration: _fieldDecoration(
                label: 'Moneda',
                icon: Icons.payments_outlined,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _currency,
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(16),
                  items: _currencies
                      .map(
                        (c) => DropdownMenuItem<String>(
                          value: c,
                          child: Text(c),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _currency = value);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),

            // TextField 2: procent reducere
            TextField(
              controller: _percentController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _calculate(),
              decoration: _fieldDecoration(
                label: 'Procent reducere',
                icon: Icons.percent_rounded,
                suffix: '%',
              ),
            ),
            const SizedBox(height: 12),

            // Procente rapide
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _quickPercents.map((p) {
                final bool selected =
                    _parse(_percentController.text) == p.toDouble();
                return ChoiceChip(
                  label: Text('$p%'),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _percentController.text = '$p');
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Butoane
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _calculate,
                    icon: const Icon(Icons.calculate_rounded),
                    label: const Text(
                      'Calculează',
                      style: TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Reset'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultRow(String label, String value,
      {bool big = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: big ? 18 : 15, color: Colors.black54),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: big ? 24 : 17,
              fontWeight: FontWeight.bold,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    if (_error != null) {
      return Container(
        key: const ValueKey('error'),
        margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFDECEA),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFD32F2F)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _error!,
                style: const TextStyle(color: Color(0xFFB71C1C), fontSize: 15),
              ),
            ),
          ],
        ),
      );
    }

    if (_discountValue == null || _finalPrice == null) {
      return const SizedBox.shrink(key: ValueKey('empty'));
    }

    return Container(
      key: ValueKey('result-$_finalPrice-$_discountValue'),
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: const [
              Icon(Icons.check_circle_rounded, color: Color(0xFF2E7D32)),
              SizedBox(width: 8),
              Text(
                'Rezultat',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _resultRow(
            'Preț inițial',
            '${_initialPrice!.toStringAsFixed(2)} $_currency',
          ),
          _resultRow(
            'Reducere aplicată',
            '${_percentUsed!.toStringAsFixed(_percentUsed! % 1 == 0 ? 0 : 2)} %',
          ),
          _resultRow(
            'Valoarea reducerii',
            '- ${_discountValue!.toStringAsFixed(2)} $_currency',
            color: const Color(0xFFD84315),
          ),
          const Divider(height: 24),
          _resultRow(
            'Preț final',
            '${_finalPrice!.toStringAsFixed(2)} $_currency',
            big: true,
            color: const Color(0xFF2E7D32),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(context),
              _buildForm(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildResult(),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
