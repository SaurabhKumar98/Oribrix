import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/home/domain/repository/home_repository.dart';
import 'package:housizy/features/home/presentation/bloc/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          HomeBloc(sl<HomeRepository>())..add(const HomeInitialLoaded()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),

          floatingActionButton: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: context.wp(15),
                height: context.wp(15),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: context.sp(25),
                ),
              ),

              SizedBox(height: context.hp(1.5)),

              Container(
                width: context.wp(15),
                height: context.wp(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF25D366),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF25D366).withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: Colors.white,
                  size: context.sp(24),
                ),
              ),
            ],
          ),

          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: context.wp(12),
                        height: context.wp(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7E7EA),
                          borderRadius: BorderRadius.circular(
                            context.radius(18),
                          ),
                        ),
                        child: Icon(
                          Icons.business_outlined,
                          color: AppColors.primary,
                          size: context.sp(24),
                        ),
                      ),

                      SizedBox(width: context.wp(3)),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Building Better,Together',
                              style: TextStyle(
                                fontSize: context.sp(22),
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                                color: const Color(0xFF1D1D1D),
                              ),
                            ),

                            SizedBox(height: context.hp(0.3)),

                            Text(
                              'Quality materials · On-time delivery\n· Best prices',
                              style: TextStyle(
                                fontSize: context.sp(13.5),
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF7B7B7B),
                              ),
                            ),
                          ],
                        ),
                      ),

                      _topIcon(
                        context,
                        icon: Icons.notifications_none_rounded,
                        count: '3',
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(1.5)),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: AppColors.primary,
                        size: context.sp(16),
                      ),

                      SizedBox(width: context.wp(1.2)),

                      Text(
                        'Site B-12',
                        style: TextStyle(
                          fontSize: context.sp(13.5),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF4B4B4B),
                        ),
                      ),

                      Text(
                        ' · Whitefield · Serviceable',
                        style: TextStyle(
                          fontSize: context.sp(13.5),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF8B8B8B),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(2.5)),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(4),
                      vertical: context.hp(2),
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(context.radius(28)),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF444444), Color(0xFF111111)],
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: context.wp(14),
                          height: context.wp(14),
                          decoration: const BoxDecoration(
                            color: Color(0xFFE16A7B),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.local_offer_outlined,
                            color: Colors.white,
                            size: context.sp(26),
                          ),
                        ),

                        SizedBox(width: context.wp(3.5)),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bulk Saver · up to 18% off',
                                style: TextStyle(
                                  fontSize: context.sp(18),
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),

                              SizedBox(height: context.hp(0.3)),

                              Text(
                                'Request a quote for BOQ > ₹1L',
                                style: TextStyle(
                                  fontSize: context.sp(13),
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                          size: context.sp(18),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: context.hp(3)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Why Oribrix?',
                            style: TextStyle(
                              fontSize: context.sp(25),
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF1D1D1D),
                            ),
                          ),

                          SizedBox(height: context.hp(0.3)),

                          Text(
                            "Built for India's contractors",
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF7B7B7B),
                            ),
                          ),
                        ],
                      ),

                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(3),
                          vertical: context.hp(0.8),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9E8EC),
                          borderRadius: BorderRadius.circular(
                            context.radius(30),
                          ),
                        ),
                        child: Text(
                          '60 min',
                          style: TextStyle(
                            fontSize: context.sp(13),
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: context.hp(2)),
                  Container(
                    height: context.hp(28),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(context.radius(30)),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/home.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      padding: EdgeInsets.all(context.wp(4)),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(context.radius(30)),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.65),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Materials. Trust. On time.',
                            style: TextStyle(
                              fontSize: context.sp(24),
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),

                          SizedBox(height: context.hp(0.5)),

                          Text(
                            'Verified suppliers · Transparent pricing · Live tracking',
                            style: TextStyle(
                              fontSize: context.sp(13),
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(3)),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Categories',
                        style: TextStyle(
                          fontSize: context.sp(25),
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1D1D1D),
                        ),
                      ),

                      Text(
                        "View All",
                        style: TextStyle(
                          fontSize: context.sp(13),
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(2)),

                  SizedBox(
                    height: context.hp(14),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: state.categories.length,
                      separatorBuilder: (_, child) {
                        return SizedBox(width: context.wp(3));
                      },
                      itemBuilder: (context, index) {
                        final category = state.categories[index];

                        return Container(
                          width: context.wp(30),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              context.radius(24),
                            ),
                            border: Border.all(color: const Color(0xFFEAEAEA)),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(context.radius(24)),
                                  ),
                                  child: Image.asset(
                                    category.image,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),

                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.wp(3),
                                  vertical: context.hp(1),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      category.title,
                                      style: TextStyle(
                                        fontSize: context.sp(16),
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1D1D1D),
                                      ),
                                    ),

                                    SizedBox(height: context.hp(0.2)),

                                    Text(
                                      '${category.brands} brands',
                                      style: TextStyle(
                                        fontSize: context.sp(12.5),
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF8C8C8C),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  SizedBox(height: context.hp(10)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _topIcon(
    BuildContext context, {
    required IconData icon,
    required String count,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, size: context.sp(28), color: const Color(0xFF1D1D1D)),

        Positioned(
          right: -5,
          top: -5,
          child: Container(
            width: context.wp(5),
            height: context.wp(5),
            decoration: const BoxDecoration(
              color: Color(0xFF1D1D1D),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              count,
              style: TextStyle(
                fontSize: context.sp(9),
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
