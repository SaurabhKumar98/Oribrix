import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/input_decoration.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/section_title.dart';

Widget buildQuantityField(BuildContext context) {
  final TextEditingController _quantityController = TextEditingController();
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,

    children: [
      sectionTitle(context, 'Quantity', required: true),

      SizedBox(height: context.hp(0.8)),

      TextField(
        controller: _quantityController,

        keyboardType: TextInputType.number,

        onChanged: (value) {
          context.read<RfqBloc>().add(QuantityChanged(value));
        },

        decoration: inputDecoration(
          context,
          hintText: 'Enter quantity',
          icon: Icons.numbers_outlined,
        ),
      ),
    ],
  );
}
