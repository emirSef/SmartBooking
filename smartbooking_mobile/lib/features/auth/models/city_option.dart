class CityOption {
  const CityOption({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

/// Seeded cities from SmartBooking database.
/// TODO: Replace with GET /api/lookups/cities when available.
const seededCities = <CityOption>[
  CityOption(
    id: 'a0000001-0000-0000-0000-000000000001',
    name: 'Sarajevo',
  ),
  CityOption(
    id: 'a0000002-0000-0000-0000-000000000001',
    name: 'Mostar',
  ),
  CityOption(
    id: 'a0000003-0000-0000-0000-000000000001',
    name: 'Tuzla',
  ),
];
