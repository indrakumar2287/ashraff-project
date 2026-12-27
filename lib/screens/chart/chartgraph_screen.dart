import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:shopping_app/screens/chart/charts_graph_controller.dart';
import 'package:stack_chart/stack_chart.dart';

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


              // MacStackChart(
              //   chartTitle: "Booking Status Chart",
              //   dateFormat: "h a",
              //   chartData: [
              //     ChartData("2024-01-01T09:00:00", "2024-01-01T10:00:00", [
              //       "Available",
              //       "Booked",
              //     ]),
              //     ChartData("2024-01-01T10:00:00", "2024-01-01T11:00:00", [
              //       "Booked",
              //       "Maintenance",
              //     ]),
              //   ],
              //   chartLabel: [
              //     ChartLabel("Available", Colors.green),
              //     ChartLabel("Booked", Colors.red),
              //     ChartLabel("Maintenance", Colors.orange),
              //   ],
              //   chartText: ChartText("20 Minutes", Colors.grey),
              //   containerHeight: 40,
              //   containerWidth: 60,
              //   backgroundColor: Colors.transparent,
              //   chartBackgroundColor: Colors.white,
              // ),

              // SizedBox(
              //   height: 200,
              //   width: Get.width,
              //   child: PieChart(
              //     PieChartData(
              //       // read about it in the PieChartData section
              //       pieTouchData: PieTouchData(
              //         touchCallback: (FlTouchEvent event, pieTouchResponse) {
              //           if (!event.isInterestedForInteractions ||
              //               pieTouchResponse == null ||
              //               pieTouchResponse.touchedSection == null) {
              //             controller.selectedCountryIndex = -1;
              //             return;
              //           }
              //           controller.selectedCountryIndex = pieTouchResponse
              //               .touchedSection!
              //               .touchedSectionIndex;

              //           controller.update();
              //         },
              //       ),
              //       sections: controller.countriesSection(),
              //     ),
              //     curve: Curves.bounceOut,
              //   ),
              // ),

              // SizedBox(height: 40),

              // Visibility(
              //   visible: controller.selectedCountryIndex != -1,
              //   child: SizedBox(
              //     height: 400,
              //     child: BarChart(
              //       BarChartData(
              //         barGroups: controller.statesSectionList(),
              //         // read about it in the BarChartData section
              //       ),
              //       duration: Duration(milliseconds: 150), // Optional
              //       curve: Curves.linear, // Optional
              //     ),
              //   ),
              // ),
            ],
          ).paddingAll(20),
        );
      },
    );
  }
}
