import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Система захисту від перенапруг',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: EnergyDevicePage(),
    );
  }
}

class EnergyDevicePage extends StatefulWidget {
  @override
  _EnergyDevicePageState createState() => _EnergyDevicePageState();
}

class _EnergyDevicePageState extends State<EnergyDevicePage>
    with SingleTickerProviderStateMixin {
  final TextEditingController voltageController = TextEditingController();
  final TextEditingController currentController = TextEditingController();
  String protectionMode = 'Нормальний';
  Color displayColor = Colors.green;
  double power = 0;
  double maxPower = 2500; // максимально допустима потужність
  String deviceType = 'Трансформатор';

  void calculateParameters() {
    final voltage = double.tryParse(voltageController.text);
    final current = double.tryParse(currentController.text);

    if (voltage == null || current == null) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Помилка введення'),
          content: Text('Будь ласка, введіть числа для напруги та струму.'),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('ОК'),
            ),
          ],
        ),
      );
      return;
    }

    power = voltage * current;

    if (voltage > 220 || current > 10) {
      protectionMode = 'Перенапруга / Перевантаження';
      displayColor = Colors.red;
    } else {
      protectionMode = 'Нормальний';
      displayColor = Colors.green;
    }

    showDialog(
      context: context,
      builder: (_) => AnimatedContainer(
        duration: Duration(milliseconds: 500),
        color: displayColor.withOpacity(0.2),
        child: AlertDialog(
          title: Row(
            children: [
              Icon(
                protectionMode == 'Нормальний'
                    ? Icons.check_circle
                    : Icons.warning,
                color: displayColor,
              ),
              SizedBox(width: 8),
              Text('Параметри пристрою'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Пристрій: $deviceType'),
              Text('Напруга: $voltage В'),
              Text('Струм: $current А'),
              Text('Потужність: ${power.toStringAsFixed(2)} Вт'),
              Text('Режим захисту: $protectionMode'),
              SizedBox(height: 10),
              LinearProgressIndicator(
                value: (power / maxPower).clamp(0, 1),
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation(displayColor),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('ОК'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Система захисту від перенапруг')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: deviceType,
                      decoration: InputDecoration(
                        labelText: 'Тип пристрою',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        'Трансформатор',
                        'Конденсатор',
                        'Двигун',
                      ].map((e) => DropdownMenuItem(
                        child: Text(e),
                        value: e,
                      )).toList(),
                      onChanged: (value) {
                        setState(() {
                          deviceType = value!;
                        });
                      },
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: voltageController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Напруга (В)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: currentController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Струм (А)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: calculateParameters,
                      child: Text('Розрахувати параметри'),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Поточна потужність: ${power.toStringAsFixed(2)} Вт',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: displayColor,
              ),
            ),
            LinearProgressIndicator(
              value: (power / maxPower).clamp(0, 1),
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation(displayColor),
            ),
          ],
        ),
      ),
    );
  }
}
