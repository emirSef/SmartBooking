class HomeCategory {
  const HomeCategory({
    required this.label,
    required this.icon,
  });

  final String label;
  final String icon;
}

class PopularTimeSlot {
  const PopularTimeSlot({
    required this.label,
  });

  final String label;
}

const homeCategories = <HomeCategory>[
  HomeCategory(label: 'Diagnostics', icon: 'diagnostics'),
  HomeCategory(label: 'Repair', icon: 'repair'),
  HomeCategory(label: 'Installation', icon: 'installation'),
  HomeCategory(label: 'Network', icon: 'network'),
  HomeCategory(label: 'Maintenance', icon: 'maintenance'),
  HomeCategory(label: 'Screen', icon: 'screen'),
];

const popularTimeSlots = <PopularTimeSlot>[
  PopularTimeSlot(label: 'Today 2:00 PM'),
  PopularTimeSlot(label: 'Today 3:30 PM'),
  PopularTimeSlot(label: 'Tomorrow 10:00 AM'),
  PopularTimeSlot(label: 'Tomorrow 1:00 PM'),
];
