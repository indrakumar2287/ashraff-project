import 'package:flutter/material.dart';

import '../models/location_models.dart';

 List<CountryModel> dummyCountries() => [
  CountryModel(
    name: 'Northland',
    population: 12454235,
    color: Colors.purple,
    states: [
      StateModel(
        name: 'Pine State',
        population: 6500000,
        districts: [
          DistrictModel(
            name: 'River District',
            population: 3500000,
            cities: [
              CityModel(name: 'Riverton', population: 2100000),
              CityModel(name: 'Brookfield', population: 1400000),
            ],
          ),
          DistrictModel(
            name: 'Highland District',
            population: 3000000,
            cities: [
              CityModel(name: 'Hillview', population: 1800000),
              CityModel(name: 'Pinecrest', population: 1200000),
            ],
          ),
        ],
      ),
      StateModel(
        name: 'Lake State',
        population: 5500000,
        districts: [
          DistrictModel(
            name: 'East Lake District',
            population: 3000000,
            cities: [
              CityModel(name: 'Lakewood', population: 1700000),
              CityModel(name: 'Eastbank', population: 1300000),
            ],
          ),
          DistrictModel(
            name: 'West Lake District',
            population: 2500000,
            cities: [
              CityModel(name: 'Westhaven', population: 1500000),
              CityModel(name: 'Clearwater', population: 1000000),
            ],
          ),
        ],
      ),
    ],
  ),
  CountryModel(
    name: 'Southland',
     color: Colors.blue, 
    population: 7834676,
    states: [
      StateModel(
        name: 'Cedar State',
        population: 5000000,
        districts: [
          DistrictModel(
            name: 'Central District',
            population: 2800000,
            cities: [
              CityModel(name: 'Cedar City', population: 1600000),
              CityModel(name: 'Maple Town', population: 1200000),
            ],
          ),
          DistrictModel(
            name: 'Coastal District',
            population: 2200000,
            cities: [
              CityModel(name: 'Sunnyport', population: 1300000),
              CityModel(name: 'Seabrook', population: 900000),
            ],
          ),
        ],
      ),
      StateModel(
        name: 'Meadow State',
        population: 4000000,
        districts: [
          DistrictModel(
            name: 'North Meadow District',
            population: 2300000,
            cities: [
              CityModel(name: 'Meadowfield', population: 1400000),
              CityModel(name: 'Greenvale', population: 900000),
            ],
          ),
          DistrictModel(
            name: 'South Meadow District',
            population: 1700000,
            cities: [
              CityModel(name: 'Southgate', population: 1000000),
              CityModel(name: 'Willowdale', population: 700000),
            ],
          ),
        ],
      ),
    ],
  ),
   CountryModel(
    name: 'Southland',
     color: Colors.yellow, 
    population: 9000000,
    states: [
      StateModel(
        name: 'Cedar State',
        population: 5000000,
        districts: [
          DistrictModel(
            name: 'Central District',
            population: 2800000,
            cities: [
              CityModel(name: 'Cedar City', population: 1600000),
              CityModel(name: 'Maple Town', population: 1200000),
            ],
          ),
          DistrictModel(
            name: 'Coastal District',
            population: 2200000,
            cities: [
              CityModel(name: 'Sunnyport', population: 1300000),
              CityModel(name: 'Seabrook', population: 900000),
            ],
          ),
        ],
      ),
      StateModel(
        name: 'Meadow State 2',
        population: 45645645,
        districts: [
          DistrictModel(
            name: 'North Meadow District',
            population: 324534,
            cities: [
              CityModel(name: 'Meadowfield', population: 1400000),
              CityModel(name: 'Greenvale', population: 900000),
            ],
          ),
          DistrictModel(
            name: 'South Meadow District',
            population: 1700000,
            cities: [
              CityModel(name: 'Southgate', population: 1000000),
              CityModel(name: 'Willowdale', population: 700000),
            ],
          ),
        ],
      ),
    ],
  ),
];
