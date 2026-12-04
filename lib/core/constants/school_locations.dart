class SchoolLocation {
  final String id;
  final String name;
  final String areaType;
  final String details;

  const SchoolLocation({
    required this.id,
    required this.name,
    required this.areaType,
    required this.details,
  });
}

class SchoolConstants {
  static const String schoolName = 'University Campus';

  static const List<String> foodCategories = [
    'All',
    'Rice Meals',
    'Snacks',
    'Noodles',
    'Burgers',
    'Drinks',
  ];

  static const List<SchoolLocation> deliveryLocations = [
    SchoolLocation(
      id: 'loc_be_201',
      name: 'BE Building - Room 201',
      areaType: 'Classroom',
      details: '2nd Floor, Business Education Wing',
    ),
    SchoolLocation(
      id: 'loc_be_305',
      name: 'BE Building - Room 305',
      areaType: 'Classroom',
      details: '3rd Floor, Business Education Wing',
    ),
    SchoolLocation(
      id: 'loc_dpt_104',
      name: 'DPT Building - Room 104',
      areaType: 'Classroom',
      details: 'Ground Floor, Lecture Hall',
    ),
    SchoolLocation(
      id: 'loc_get_302',
      name: 'GET Building - Room 302',
      areaType: 'Classroom',
      details: '3rd Floor, Engineering & Tech Wing',
    ),
    SchoolLocation(
      id: 'loc_lib_lobby',
      name: 'Main Library - Lobby',
      areaType: 'School Building',
      details: 'Ground Floor Entrance Desk',
    ),
    SchoolLocation(
      id: 'loc_faculty',
      name: 'Faculty Lounge - Admin Hall',
      areaType: 'School Building',
      details: '2nd Floor, Teachers & Staff Area',
    ),
    SchoolLocation(
      id: 'loc_pickup_canteen',
      name: 'Main Canteen - Pickup Counter',
      areaType: 'Pickup Area',
      details: 'Designated express pickup window',
    ),
    SchoolLocation(
      id: 'loc_pickup_quad',
      name: 'Student Center - Quad Gazebo',
      areaType: 'Pickup Area',
      details: 'Central campus waiting area',
    ),
  ];
}
