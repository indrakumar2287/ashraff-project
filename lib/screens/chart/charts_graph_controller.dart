import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:shopping_app/screens/chart/data/city_data.dart';

class ChartsGraphController extends GetxController {
  // List<PieChartSectionData> sections = [
  //   PieChartSectionData(
  //     color: redColor,
  //     title: "India",

  //     // titleStyle: TextStyle(color: whiteColor, fontSize: 20),
  //   ),
  //   PieChartSectionData(color: blueColor),
  // ];

  int selectedCountryIndex = -1;

  List<PieChartSectionData> countriesSection() =>
      List.generate(dummyCountries().length, (index) {
        final country = dummyCountries()[index];

        final isTouched = index == selectedCountryIndex;

        return PieChartSectionData(
          color: country.color,
          value: double.tryParse(country.population.toString()) ?? 10,
          title: "${country.name}\n${country.population}",
          titleStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          radius: 80,

          // titlePositionPercentageOffset: titlePositionPercentageOffsets[i],
          borderSide: isTouched
              ? const BorderSide(color: whiteColor, width: 6)
              : BorderSide(color: whiteColor.withValues(alpha: 0)),
        );
      });

  // States Section
  int selectedStateIndex = -1;

  List<BarChartGroupData> statesSectionList() {
    if (selectedCountryIndex == -1) {
      return [];
    }

    final states = dummyCountries()[selectedCountryIndex].states;

    return List.generate(states.length, (index) {
      final state = states[index];

      final isTouched = index == selectedStateIndex;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: state.population.toDouble(),
            // gradient: _barsGradient,
            label: BarChartRodLabel(
              text: state.name.toString(),
              style: TextStyle(
                color: darkCyan,
                fontWeight: FontWeight.bold,
                fontSize: isTouched ? 40 : 18,
              ),
            ),
          ),
        ],
      );
    });
  }
}
