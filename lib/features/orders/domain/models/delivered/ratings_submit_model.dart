class RatingSubmitModel {
  final List<RatingItemModel> ratings;

  const RatingSubmitModel({required this.ratings});

  Map<String, dynamic> toJson() {
    return {'ratings': ratings.map((e) => e.toJson()).toList()};
  }
}

class RatingItemModel {
  final String vendorProductId;
  final int rating;
  final String comment;

  const RatingItemModel({
    required this.vendorProductId,
    required this.rating,
    required this.comment,
  });

  Map<String, dynamic> toJson() {
    return {
      'vendorProductId': vendorProductId,
      'rating': rating,
      'comment': comment,
    };
  }
}
