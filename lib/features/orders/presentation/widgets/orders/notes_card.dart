import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

class NotesCard extends StatelessWidget {
  final String? notes;

  const NotesCard({super.key, this.notes});

  @override
  Widget build(BuildContext context) {
    if (notes == null || notes!.isEmpty) {
      return const SizedBox();
    }

    return Card(
      elevation: .5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(context.wp(4)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Delivery Notes",
              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: context.hp(1.5)),

            Text(
              notes!,
              style: TextStyle(fontSize: context.sp(15), height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
