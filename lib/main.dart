import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Valyuta Kurslari',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: const CurrencyPage(),
    );
  }
}

// 1. Valyuta Modeli
class Currency {
  int? id;
  String? code;
  String? ccy;
  String? ccyNmRU;
  String? ccyNmUZ;
  String? ccyNmUZC;
  String? ccyNmEN;
  String? nominal;
  String? rate;
  String? diff;
  String? date;

  Currency(
      {this.id,
        this.code,
        this.ccy,
        this.ccyNmRU,
        this.ccyNmUZ,
        this.ccyNmUZC,
        this.ccyNmEN,
        this.nominal,
        this.rate,
        this.diff,
        this.date});

  Currency.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    code = json['Code'];
    ccy = json['Ccy'];
    ccyNmRU = json['CcyNm_RU'];
    ccyNmUZ = json['CcyNm_UZ'];
    ccyNmUZC = json['CcyNm_UZC'];
    ccyNmEN = json['CcyNm_EN'];
    nominal = json['Nominal'];
    rate = json['Rate'];
    diff = json['Diff'];
    date = json['Date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['Code'] = this.code;
    data['Ccy'] = this.ccy;
    data['CcyNm_RU'] = this.ccyNmRU;
    data['CcyNm_UZ'] = this.ccyNmUZ;
    data['CcyNm_UZC'] = this.ccyNmUZC;
    data['CcyNm_EN'] = this.ccyNmEN;
    data['Nominal'] = this.nominal;
    data['Rate'] = this.rate;
    data['Diff'] = this.diff;
    data['Date'] = this.date;
    return data;
  }
}

class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> {
  late Future<List<Currency>> futureCurrencies;

  // --- KALKULYATOR UCHUN O'ZGARUVCHILAR ---
  final TextEditingController _controller = TextEditingController();
  Currency? _selectedCurrency;
  double _result = 0.0;

  @override
  void initState() {
    super.initState();
    futureCurrencies = fetchCurrencies();
  }

  Future<List<Currency>> fetchCurrencies() async {
    final response = await http.get(Uri.parse('https://cbu.uz/uz/arkhiv-kursov-valyut/json/'));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Currency.fromJson(data)).toList();
    } else {
      throw Exception('Ma\'lumotlarni yuklashda xatolik yuz berdi');
    }
  }

  Future<void> _refresh() async {
    setState(() {
      futureCurrencies = fetchCurrencies();
      _controller.clear(); // Yangilanganda kalkulyatorni tozalash
      _result = 0.0;
    });
  }

  // --- HISOBLASH FUNKSIYASI ---
  void _calculate() {
    if (_selectedCurrency != null && _controller.text.isNotEmpty) {
      // Matnni raqamga aylantiramiz (agar xato bo'lsa 0 oladi)
      double amount = double.tryParse(_controller.text) ?? 0;
      double rate = double.tryParse(_selectedCurrency?.rate ?? '0') ?? 0.0;
      setState(() {
        _result = amount * rate;
      });
    } else {
      setState(() {
        _result = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Valyuta Kurslari",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.indigo,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refresh,
          )
        ],
      ),
      body: FutureBuilder<List<Currency>>(
        future: futureCurrencies,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Xatolik: ${snapshot.error}"));
          } else if (snapshot.hasData) {

              // Agar valyuta hali tanlanmagan bo'lsa, ro'yxatning birinchisini tanlaymiz
              if ((snapshot.data?.isNotEmpty ?? false)) {
                _selectedCurrency ??= snapshot.data!.first;
              }

            return Column(
              children: [
                // --- 1. KALKULYATOR QISMI ---
                Card(
                  margin: const EdgeInsets.all(12),
                  color: Colors.indigo.shade50, // Och ko'k fon
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text("Valyuta Kalkulyatori",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            // Summani kiritish
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(
                                  labelText: "Miqdor",
                                  hintText: "Masalan: 100",
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  filled: true,
                                  fillColor: Colors.white,
                                ),
                                onChanged: (val) => _calculate(), // Yozganda avtomatik hisoblash
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Valyutani tanlash (Dropdown)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: Colors.grey),
                              ),
                              child: DropdownButton<Currency>(
                                value: _selectedCurrency,
                                underline: Container(), // Chiziqni olib tashlash
                                icon: const Icon(Icons.arrow_drop_down, color: Colors.indigo),
                                items: snapshot.data!.map((Currency currency) {
                                  return DropdownMenuItem<Currency>(
                                    value: currency,
                                    child: Text(
                                      currency.code ?? currency.ccy ?? '',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (Currency? newValue) {
                                  setState(() {
                                    _selectedCurrency = newValue;
                                    _calculate(); // Valyuta o'zgarsa ham hisoblash
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        // Natija
                        Text(
                          "${_controller.text.isEmpty ? '0' : _controller.text} ${_selectedCurrency?.code ?? ''} =",
                          style: const TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        Text(
                          "${_result.toStringAsFixed(2)} UZS",
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // --- 2. RO'YXAT QISMI ---
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView.builder(
                      itemCount: snapshot.data!.length,
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                      itemBuilder: (context, index) {
                        final currency = snapshot.data![index];
                        final String rateS = currency.rate ?? '0';
                        final String diffS = currency.diff ?? '0';
                        final String codeS = currency.code ?? currency.ccy ?? '';
                        final String title = currency.ccyNmUZ ?? currency.ccy ?? currency.ccyNmEN ?? codeS;
                        bool isPositive = !diffS.startsWith('-');

                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.indigo.withOpacity(0.1),
                              child: Text(
                                codeS,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Colors.indigo
                                ),
                              ),
                            ),
                            title: Text(
                              title,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text("1 ${codeS} = ${rateS} UZS"),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "${rateS} so'm",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  "${isPositive ? '+' : ''}${diffS}",
                                  style: TextStyle(
                                    color: isPositive ? Colors.green : Colors.red,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          }
          return const Center(child: Text("Ma'lumot mavjud emas"));
        },
      ),
    );
  }
}