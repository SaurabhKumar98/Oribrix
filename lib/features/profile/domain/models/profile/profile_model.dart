class ProfileModel {
  final String image;
  final String username;
  final String name;
  final String tier;
  final String joinedYear;
  final int orders;
  final int sites;
  final int oneTap;
  final String description;

  const ProfileModel({
    required this.image,
    required this.username,
    required this.name,
    required this.tier,
    required this.joinedYear,
    required this.orders,
    required this.sites,
    required this.oneTap,
    required this.description,
  });
}
