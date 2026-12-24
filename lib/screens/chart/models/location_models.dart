import 'dart:ui';

import 'package:flutter/material.dart';

class CountryModel {
  final String name;
  final int population;
  final Color? color;
  final List<StateModel> states;

  const CountryModel({
    required this.name,
    required this.population,
    required this.states,
     this.color = Colors.red,
  });
}

class StateModel {
  final String name;
  final int population;
  final List<DistrictModel> districts;

  const StateModel({
    required this.name,
    required this.population,
    required this.districts,
  });
}

class DistrictModel {
  final String name;
  final int population;
  final List<CityModel> cities;

  const DistrictModel({
    required this.name,
    required this.population,
    required this.cities,
  });
}

class CityModel {
  final String name;
  final int population;

  const CityModel({required this.name, required this.population});
}
