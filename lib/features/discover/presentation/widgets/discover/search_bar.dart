import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/utils/debouncer.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_event.dart';

class DiscoverSearchBar extends StatefulWidget {
  const DiscoverSearchBar({super.key});

  @override
  State<DiscoverSearchBar> createState() => _DiscoverSearchBarState();
}

class _DiscoverSearchBarState extends State<DiscoverSearchBar> {
  final Debouncer _debouncer = Debouncer(milliseconds: 400);

  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: context.hp(7),
      padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.radius(40)),
        border: Border.all(color: const Color(0xFFE4E4E4)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            color: const Color(0xFF9B9B9B),
            size: context.sp(24),
          ),

          SizedBox(width: context.wp(3)),

          Expanded(
            child: TextField(
              cursorColor: AppColors.primary,
              decoration: InputDecoration(
                hintText: 'Try "sariya 12mm"...',
                hintStyle: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFFAAAAAA),
                ),

                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,

                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (value) {
                _debouncer.run(() {
                  context.read<DiscoverBloc>().add(
                    DiscoverSearchChanged(value),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
