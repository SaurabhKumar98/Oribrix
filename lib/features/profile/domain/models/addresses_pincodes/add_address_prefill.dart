/// Prefill for Add Address when coming from "Use live location".
/// House / building number is intentionally omitted — user enters it manually.
class AddAddressPrefill {
  final String address;
  final String landmark;
  final String city;
  final String state;
  final String pincode;
  final double latitude;
  final double longitude;

  const AddAddressPrefill({
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pincode,
    required this.latitude,
    required this.longitude,
  });
}
