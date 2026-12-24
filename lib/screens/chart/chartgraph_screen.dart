import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:shopping_app/screens/chart/charts_graph_controller.dart';

class ChartAndGraphScreen extends StatefulWidget {
  const ChartAndGraphScreen({super.key});

  @override
  State<ChartAndGraphScreen> createState() => _ChartAndGraphScreenState();
}

class _ChartAndGraphScreenState extends State<ChartAndGraphScreen> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChartsGraphController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(title: Text("City List")),
          body: Column(
            children: [
              SizedBox(
                height: 200,
                width: Get.width,
                child: PieChart(
                  PieChartData(
                    // read about it in the PieChartData section
                    pieTouchData: PieTouchData(
                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                        if (!event.isInterestedForInteractions ||
                            pieTouchResponse == null ||
                            pieTouchResponse.touchedSection == null) {
                          controller.selectedCountryIndex = -1;
                          return;
                        }
                        controller.selectedCountryIndex = pieTouchResponse
                            .touchedSection!
                            .touchedSectionIndex;

                        controller.update();
                      },
                    ),
                    sections: controller.countriesSection(),
                  ),
                  curve: Curves.bounceOut,
                ),
              ),

              SizedBox(height: 40),

              Visibility(
                visible: controller.selectedCountryIndex != -1,
                child: SizedBox(
                  height: 400,
                  child: BarChart(
                    BarChartData(
                      barGroups: controller.statesSectionList(),
                      // read about it in the BarChartData section
                    ),
                    duration: Duration(milliseconds: 150), // Optional
                    curve: Curves.linear, // Optional
                  ),
                ),
              ),
            ],
          ).paddingAll(20),
        );
      },
    );
  }
}
