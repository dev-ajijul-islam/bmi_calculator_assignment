import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

enum WeightType { kg, ib }

enum HeightType { m, cm, feetInch }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double? result;
  String category = "";
  Color categoryColor = Colors.grey;

  WeightType weightType = WeightType.kg;
  HeightType heightType = HeightType.m;

  final TextEditingController kgController = TextEditingController();
  final TextEditingController ibController = TextEditingController();
  final TextEditingController mController = TextEditingController();
  final TextEditingController cmController = TextEditingController();
  final TextEditingController feetController = TextEditingController();
  final TextEditingController inchController = TextEditingController();

  num ibToKg() {
    num ib = num.parse(ibController.text);
    return ib * 0.45359237;
  }

  num cmToM() {
    num cm = num.parse(cmController.text);
    return cm / 100;
  }

  num feetToM() {
    num feet = num.parse(feetController.text);
    num inch = num.parse(
      inchController.text.isEmpty ? '0' : inchController.text,
    );
    num totalInch = (feet * 12) + inch;
    return totalInch * 0.0254;
  }

  void normalizeHeight() {
    double feet = double.tryParse(feetController.text) ?? 0;
    double inches = double.tryParse(inchController.text) ?? 0;
    double extraInches = (feet - feet.floor()) * 12;
    feet = feet.floorToDouble();
    inches += extraInches;
    if (inches >= 12) {
      feet += (inches ~/ 12);
      inches = inches % 12;
    }
    feetController.text = feet.toStringAsFixed(0);
    inchController.text = inches.toStringAsFixed(0);
  }

  void calculateBMI() {
    try {
      num weight = weightType == WeightType.kg
          ? num.parse(kgController.text)
          : ibToKg();
      num height = heightType == HeightType.cm
          ? cmToM()
          : heightType == HeightType.feetInch
          ? feetToM()
          : num.parse(mController.text);

      if (weight <= 0 || height <= 0) {
        showSnackBar("Please enter valid input");
        return;
      }

      setState(() {
        result = weight / (height * height);
        if (result! < 18.5) {
          category = "Underweight";
          categoryColor = Colors.blue;
        } else if (result! < 25) {
          category = "Normal";
          categoryColor = Colors.green;
        } else if (result! < 30) {
          category = "Overweight";
          categoryColor = Colors.orange;
        } else {
          category = "Obese";
          categoryColor = Colors.red;
        }
      });

      kgController.clear();
      ibController.clear();
      mController.clear();
      cmController.clear();
      feetController.clear();
      inchController.clear();
    } catch (e) {
      showSnackBar("Please input valid value!");
    }
  }

  void showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  Widget _getRadialGauge() {
    return SfRadialGauge(
      axes: <RadialAxis>[
        RadialAxis(
          minimum: 0,
          maximum: 50,
          ranges: <GaugeRange>[
            GaugeRange(startValue: 0, endValue: 18.5, color: Colors.blue),
            GaugeRange(startValue: 18.5, endValue: 25, color: Colors.green),
            GaugeRange(startValue: 25, endValue: 30, color: Colors.orange),
            GaugeRange(startValue: 30, endValue: 50, color: Colors.red),
          ],
          pointers: <GaugePointer>[NeedlePointer(value: result ?? 0)],
          annotations: <GaugeAnnotation>[
            GaugeAnnotation(
              widget: Text(
                result!.toStringAsFixed(1),
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              angle: 90,
              positionFactor: 0.5,
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    super.dispose();

    @override
    void dispose() {
      kgController.dispose();
      ibController.dispose();
      mController.dispose();
      cmController.dispose();
      feetController.dispose();
      inchController.dispose();
    }

    ;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text("BMI Calculator"),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Text(
            "Weight (kg/ib)",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          SegmentedButton(
            segments: [
              ButtonSegment(value: WeightType.kg, label: Text("Kg")),
              ButtonSegment(value: WeightType.ib, label: Text("Ib")),
            ],
            selected: {weightType},
            onSelectionChanged: (value) {
              setState(() {
                weightType = value.first;
              });
            },
          ),
          SizedBox(height: 10),
          if (weightType == WeightType.kg)
            TextField(
              controller: kgController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Weight (kg)",
                hintText: "Weight (kg)",
              ),
            )
          else
            TextField(
              controller: ibController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Weight (ib)",
                hintText: "Weight (ib)",
              ),
            ),
          SizedBox(height: 20),
          Text(
            "Height (m/cm/feetInch)",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          SegmentedButton(
            segments: [
              ButtonSegment(value: HeightType.m, label: Text("Meter")),
              ButtonSegment(value: HeightType.cm, label: Text("Centimeter")),
              ButtonSegment(
                value: HeightType.feetInch,
                label: Text("Feet/Inch"),
              ),
            ],
            selected: {heightType},
            onSelectionChanged: (value) {
              setState(() {
                heightType = value.first;
              });
            },
          ),
          SizedBox(height: 10),
          if (heightType == HeightType.m)
            TextField(
              controller: mController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "Height(m)",
                labelText: "Height(m)",
              ),
            )
          else if (heightType == HeightType.cm)
            TextField(
              controller: cmController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "Height(cm)",
                labelText: "Height(cm)",
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: feetController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "Feet",
                      labelText: "Feet",
                    ),
                    onChanged: (value) => normalizeHeight(),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: inchController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "Inch",
                      labelText: "Inch",
                    ),
                    onChanged: (value) => normalizeHeight(),
                  ),
                ),
              ],
            ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: calculateBMI,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text("Calculate BMI"),
          ),
          SizedBox(height: 25),
          if (result != null)
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Your BMI Status",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30),
                      child: SizedBox(height: 220, child: _getRadialGauge()),
                    ),
                    Chip(
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.symmetric(horizontal: 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                      label: Text(
                        category,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: categoryColor,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
