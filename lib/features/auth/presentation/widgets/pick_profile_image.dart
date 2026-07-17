// import 'dart:io';

// import 'package:image_picker/image_picker.dart';

// Future<void> pickProfileImage() async {
//   final picker = ImagePicker();

//   final XFile? file = await picker.pickImage(
//     source: ImageSource.gallery,
//     imageQuality: 80,
//   );

//   if (file != null) {
//     setState(() {
//       profileImage = File(file.path);
//     });
//   }
// }