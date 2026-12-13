// Copyright 2026 Google LLC
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

/// A preset city coordinate entry for manual location selection (e.g., on
/// Android TV or devices without GPS).
class PresetCity {
  final String name;
  final String country;
  final double latitude;
  final double longitude;

  const PresetCity({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  String get displayName => '$name, $country';
}

/// Curated short list of major world cities sorted alphabetically.
const List<PresetCity> presetCities = <PresetCity>[
  PresetCity(
    name: 'Amsterdam',
    country: 'Netherlands',
    latitude: 52.37,
    longitude: 4.90,
  ),
  PresetCity(
    name: 'Anchorage',
    country: 'USA',
    latitude: 61.22,
    longitude: -149.90,
  ),
  PresetCity(
    name: 'Athens',
    country: 'Greece',
    latitude: 37.98,
    longitude: 23.73,
  ),
  PresetCity(
    name: 'Auckland',
    country: 'New Zealand',
    latitude: -36.85,
    longitude: 174.76,
  ),
  PresetCity(
    name: 'Bangkok',
    country: 'Thailand',
    latitude: 13.76,
    longitude: 100.50,
  ),
  PresetCity(
    name: 'Beijing',
    country: 'China',
    latitude: 39.90,
    longitude: 116.41,
  ),
  PresetCity(
    name: 'Bengaluru',
    country: 'India',
    latitude: 12.97,
    longitude: 77.59,
  ),
  PresetCity(
    name: 'Berlin',
    country: 'Germany',
    latitude: 52.52,
    longitude: 13.40,
  ),
  PresetCity(
    name: 'Bogotá',
    country: 'Colombia',
    latitude: 4.71,
    longitude: -74.07,
  ),
  PresetCity(
    name: 'Boston',
    country: 'USA',
    latitude: 42.36,
    longitude: -71.06,
  ),
  PresetCity(
    name: 'Buenos Aires',
    country: 'Argentina',
    latitude: -34.60,
    longitude: -58.38,
  ),
  PresetCity(
    name: 'Cairo',
    country: 'Egypt',
    latitude: 30.04,
    longitude: 31.24,
  ),
  PresetCity(
    name: 'Cape Town',
    country: 'South Africa',
    latitude: -33.92,
    longitude: 18.42,
  ),
  PresetCity(
    name: 'Chicago',
    country: 'USA',
    latitude: 41.88,
    longitude: -87.63,
  ),
  PresetCity(
    name: 'Dallas',
    country: 'USA',
    latitude: 32.78,
    longitude: -96.80,
  ),
  PresetCity(
    name: 'Denver',
    country: 'USA',
    latitude: 39.74,
    longitude: -104.99,
  ),
  PresetCity(
    name: 'Dubai',
    country: 'UAE',
    latitude: 25.20,
    longitude: 55.27,
  ),
  PresetCity(
    name: 'Dublin',
    country: 'Ireland',
    latitude: 53.35,
    longitude: -6.26,
  ),
  PresetCity(
    name: 'Hong Kong',
    country: 'China',
    latitude: 22.32,
    longitude: 114.17,
  ),
  PresetCity(
    name: 'Honolulu',
    country: 'USA',
    latitude: 21.31,
    longitude: -157.86,
  ),
  PresetCity(
    name: 'Istanbul',
    country: 'Turkey',
    latitude: 41.01,
    longitude: 28.98,
  ),
  PresetCity(
    name: 'Jakarta',
    country: 'Indonesia',
    latitude: -6.21,
    longitude: 106.85,
  ),
  PresetCity(
    name: 'Johannesburg',
    country: 'South Africa',
    latitude: -26.20,
    longitude: 28.05,
  ),
  PresetCity(
    name: 'Lagos',
    country: 'Nigeria',
    latitude: 6.52,
    longitude: 3.38,
  ),
  PresetCity(
    name: 'Lima',
    country: 'Peru',
    latitude: -12.05,
    longitude: -77.04,
  ),
  PresetCity(
    name: 'Lisbon',
    country: 'Portugal',
    latitude: 38.72,
    longitude: -9.14,
  ),
  PresetCity(
    name: 'London',
    country: 'UK',
    latitude: 51.51,
    longitude: -0.13,
  ),
  PresetCity(
    name: 'Los Angeles',
    country: 'USA',
    latitude: 34.05,
    longitude: -118.24,
  ),
  PresetCity(
    name: 'Madrid',
    country: 'Spain',
    latitude: 40.42,
    longitude: -3.70,
  ),
  PresetCity(
    name: 'Melbourne',
    country: 'Australia',
    latitude: -37.81,
    longitude: 144.96,
  ),
  PresetCity(
    name: 'Mexico City',
    country: 'Mexico',
    latitude: 19.43,
    longitude: -99.13,
  ),
  PresetCity(
    name: 'Miami',
    country: 'USA',
    latitude: 25.76,
    longitude: -80.19,
  ),
  PresetCity(
    name: 'Moscow',
    country: 'Russia',
    latitude: 55.76,
    longitude: 37.62,
  ),
  PresetCity(
    name: 'Mumbai',
    country: 'India',
    latitude: 19.08,
    longitude: 72.88,
  ),
  PresetCity(
    name: 'Nairobi',
    country: 'Kenya',
    latitude: -1.29,
    longitude: 36.82,
  ),
  PresetCity(
    name: 'New Delhi',
    country: 'India',
    latitude: 28.61,
    longitude: 77.21,
  ),
  PresetCity(
    name: 'New York',
    country: 'USA',
    latitude: 40.71,
    longitude: -74.01,
  ),
  PresetCity(
    name: 'Paris',
    country: 'France',
    latitude: 48.86,
    longitude: 2.35,
  ),
  PresetCity(
    name: 'Phoenix',
    country: 'USA',
    latitude: 33.45,
    longitude: -112.07,
  ),
  PresetCity(
    name: 'Reykjavik',
    country: 'Iceland',
    latitude: 64.15,
    longitude: -21.94,
  ),
  PresetCity(
    name: 'Rio de Janeiro',
    country: 'Brazil',
    latitude: -22.91,
    longitude: -43.17,
  ),
  PresetCity(
    name: 'Rome',
    country: 'Italy',
    latitude: 41.90,
    longitude: 12.50,
  ),
  PresetCity(
    name: 'San Francisco',
    country: 'USA',
    latitude: 37.77,
    longitude: -122.42,
  ),
  PresetCity(
    name: 'Santiago',
    country: 'Chile',
    latitude: -33.45,
    longitude: -70.67,
  ),
  PresetCity(
    name: 'São Paulo',
    country: 'Brazil',
    latitude: -23.55,
    longitude: -46.63,
  ),
  PresetCity(
    name: 'Seattle',
    country: 'USA',
    latitude: 47.61,
    longitude: -122.33,
  ),
  PresetCity(
    name: 'Seoul',
    country: 'South Korea',
    latitude: 37.57,
    longitude: 126.98,
  ),
  PresetCity(
    name: 'Shanghai',
    country: 'China',
    latitude: 31.23,
    longitude: 121.47,
  ),
  PresetCity(
    name: 'Singapore',
    country: 'Singapore',
    latitude: 1.35,
    longitude: 103.82,
  ),
  PresetCity(
    name: 'Stockholm',
    country: 'Sweden',
    latitude: 59.33,
    longitude: 18.07,
  ),
  PresetCity(
    name: 'Sydney',
    country: 'Australia',
    latitude: -33.87,
    longitude: 151.21,
  ),
  PresetCity(
    name: 'Taipei',
    country: 'Taiwan',
    latitude: 25.03,
    longitude: 121.57,
  ),
  PresetCity(
    name: 'Tokyo',
    country: 'Japan',
    latitude: 35.68,
    longitude: 139.65,
  ),
  PresetCity(
    name: 'Toronto',
    country: 'Canada',
    latitude: 43.65,
    longitude: -79.38,
  ),
  PresetCity(
    name: 'Vancouver',
    country: 'Canada',
    latitude: 49.28,
    longitude: -123.12,
  ),
  PresetCity(
    name: 'Vienna',
    country: 'Austria',
    latitude: 48.21,
    longitude: 16.37,
  ),
  PresetCity(
    name: 'Vilnius',
    country: 'Lithuania',
    latitude: 54.69,
    longitude: 25.28,
  ),
  PresetCity(
    name: 'Warsaw',
    country: 'Poland',
    latitude: 52.23,
    longitude: 21.01,
  ),
  PresetCity(
    name: 'Zurich',
    country: 'Switzerland',
    latitude: 47.37,
    longitude: 8.54,
  ),
];
