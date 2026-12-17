import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:housizy/core/services/notifications/notification_constants.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'package:housizy/features/rmc/domain/models/rmc_lead.dart';
import 'package:housizy/features/search/domain/models/search_response_model.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';
import 'package:housizy/features/rmc/domain/models/rmc_pagination.dart';
import 'package:housizy/features/rmc/domain/rmc_rules.dart';

void main() {
  test('uuid v4 uses the version and variant bits', () {
    final id = generateUuidV4(Random(7));
    expect(
      id,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(generateUuidV4(Random(7)), id);
    expect(generateUuidV4(Random(8)), isNot(id));
  });

  test('pour dates stay on the India calendar day', () {
    expect(
      parseIndiaCalendarDate('2026-12-10T00:00:00.000Z'),
      DateTime(2026, 12, 10),
    );
    expect(parseIndiaCalendarDate('2026-02-31'), isNull);
    expect(formatIndiaDate(DateTime(2026, 12, 10, 18, 30)), '2026-12-10');
    expect(formatPourDate('2026-12-10'), '10 Dec 2026');

    final today = indiaToday(DateTime.utc(2026, 12, 9, 20));
    expect(today, DateTime(2026, 12, 10));
  });

  test('status labels and indian mobile numbers', () {
    expect(rmcStatusLabel('PENDING'), 'Pending');
    expect(rmcStatusLabel('in_progress'), 'In progress');
    expect(rmcStatusLabel('SUCCESS'), 'Success');
    expect(normalizeIndianMobile('+91 98765 43210'), '9876543210');
    expect(normalizeIndianMobile('09876543210'), '9876543210');
    expect(isValidIndianMobile('9876543210'), isTrue);
    expect(isValidIndianMobile('1234567890'), isFalse);
  });

  test('listing options are submitted exactly as returned', () {
    final page = RmcListingsPage.fromJson({
      'success': true,
      'message': 'ok',
      'data': {
        'categories': ['Premium', 'Standard'],
        'pagination': {'page': 1, 'limit': 10, 'total': 2, 'totalPages': 1},
        'listings': [
          {
            '_id': 'newer',
            'name': 'Newer plant',
            'category': 'Premium',
            'description': 'Pump available',
            'location': 'Hyderabad',
            'logoUrl': 'https://cdn.example/logo.png',
            'grade': {
              'options': [
                'M25',
                {'label': 'M30 grade', 'value': 'M30'},
              ],
            },
            'pump': {
              'options': [' Not sure '],
            },
            'quantity': {'unit': 'm³'},
            'pourDate': {'earliestDate': '2026-12-10'},
          },
          {'_id': 'older', 'name': 'Older plant'},
        ],
      },
    });

    expect(page.listings.map((item) => item.id).toList(), ['newer', 'older']);
    expect(page.categories, ['Premium', 'Standard']);
    final listing = page.listings.first;
    expect(listing.gradeOptions.first.submitted, 'M25');
    expect(listing.gradeOptions.last.submitted, 'M30');
    expect(listing.pumpOptions.single.submitted, ' Not sure ');
    expect(listing.quantityUnit, 'm³');
    expect(listing.earliestPourDate, DateTime(2026, 12, 10));
    expect(listing.logoUrl, 'https://cdn.example/logo.png');
  });

  test('quote body matches the lead contract and keeps one submission id', () {
    final listing = RmcListing.fromJson({
      '_id': '507f1f77bcf86cd799439011',
      'name': 'Oribrix RMC',
      'grade': {
        'options': ['M25'],
      },
      'pump': {
        'options': ['Not sure'],
      },
      'quantity': {'unit': 'm³'},
      'pourDate': {'earliestDate': '2026-12-10'},
    });
    const draft = RmcQuoteDraft(
      gradeKey: 'M25',
      quantityText: '20',
      pumpKey: 'Not sure',
      pourDate: null,
      name: ' Example Customer ',
      mobile: '+91 9876543210',
      siteAddress: ' Site address with a landmark ',
    );
    final dated = RmcQuoteDraft(
      gradeKey: draft.gradeKey,
      quantityText: draft.quantityText,
      pumpKey: draft.pumpKey,
      pourDate: DateTime(2026, 12, 10),
      name: draft.name,
      mobile: draft.mobile,
      siteAddress: draft.siteAddress,
    );

    expect(
      validateRmcQuote(listing: listing, draft: draft),
      'Select a pour date.',
    );
    expect(validateRmcQuote(listing: listing, draft: dated), isNull);

    final request = buildRmcLeadRequest(
      listing: listing,
      draft: dated,
      submissionId: '7534a45c-0fc2-47f4-b6de-1b663ba2d63d',
    );
    expect(request.toJson(), {
      'listingId': '507f1f77bcf86cd799439011',
      'submissionId': '7534a45c-0fc2-47f4-b6de-1b663ba2d63d',
      'grade': 'M25',
      'quantity': 20,
      'pump': 'Not sure',
      'pourDate': '2026-12-10',
      'contact': {
        'name': 'Example Customer',
        'mobile': '9876543210',
        'siteAddress': 'Site address with a landmark',
      },
    });
  });

  test('a changed listing clears selections that are no longer offered', () {
    final listing = RmcListing.fromJson({
      '_id': '1',
      'grade': {
        'options': ['M30'],
      },
      'pump': {
        'options': ['Not sure'],
      },
      'pourDate': {'earliestDate': '2026-12-12'},
    });
    final next = reconcileRmcSelection(
      listing: listing,
      gradeKey: 'M25',
      pumpKey: 'Not sure',
      pourDate: DateTime(2026, 12, 10),
    );
    expect(next.gradeKey, isNull);
    expect(next.pumpKey, 'Not sure');
    expect(next.pourDate, isNull);
    expect(
      rmcSelectionCleared(
        previousGrade: 'M25',
        previousPump: 'Not sure',
        previousPourDate: DateTime(2026, 12, 10),
        next: next,
      ),
      isTrue,
    );
    expect(
      shouldRefreshRmcListing(400, 'Grade is no longer available'),
      isTrue,
    );
    expect(shouldRefreshRmcListing(409, 'Already submitted'), isFalse);
    expect(shouldRefreshRmcListing(404, 'Not found'), isFalse);
  });

  test('lead history reads the saved request', () {
    final page = RmcLeadsPage.fromJson({
      'success': true,
      'message': 'ok',
      'data': {
        'leads': [
          {
            '_id': 'lead-1',
            'listingId': '507f1f77bcf86cd799439011',
            'status': 'SUCCESS',
            'grade': 'M25',
            'quantity': 20,
            'pump': 'Not sure',
            'pourDate': '2026-12-10',
            'listing': {'name': 'Oribrix RMC'},
            'contact': {
              'name': 'Example Customer',
              'mobile': '9876543210',
              'siteAddress': 'Site address with a landmark',
            },
          },
        ],
        'pagination': {'page': 1, 'limit': 10, 'total': 1, 'totalPages': 1},
      },
    });

    final lead = page.leads.single;
    expect(lead.id, 'lead-1');
    expect(lead.status, 'SUCCESS');
    expect(rmcStatusLabel(lead.status), 'Success');
    expect(lead.listingName, 'Oribrix RMC');
    expect(formatRmcQuantity(lead.quantity, 'm³'), '20 m³');
    expect(lead.contactMobile, '9876543210');
    expect(
      rmcHasMore(pagination: page.pagination, itemCount: page.leads.length),
      isFalse,
    );
    expect(
      rmcHasMore(
        pagination: const RmcPagination(page: 1, limit: 10, totalPages: 3),
        itemCount: 10,
      ),
      isTrue,
    );
  });

  test('home and search read rmcListings and keep an empty product list', () {
    const listingJson = {
      '_id': '507f1f77bcf86cd799439011',
      'name': 'Lucknow Ready-Mix Concrete',
      'category': 'Ready-mix concrete',
      'description': 'Concrete for residential and commercial pours',
      'location': 'Lucknow',
      'logoUrl': '',
      'grade': {
        'options': ['M25', 'M30'],
      },
      'pump': {
        'options': ['Required', 'Not sure'],
      },
      'quantity': {'unit': 'm³'},
      'pourDate': {'earliestDate': '2026-12-10'},
    };
    const rmcListings = {
      'listings': [listingJson],
      'categories': ['Ready-mix concrete'],
      'pagination': {'page': 1, 'limit': 10, 'total': 1, 'totalPages': 1},
    };

    final home = HomeData.fromJson({'rmcListings': rmcListings});
    final listing = home.rmcListings.listings.single;
    expect(listing.id, '507f1f77bcf86cd799439011');
    expect(listing.gradeOptions.map((option) => option.submitted), ['M25', 'M30']);
    expect(listing.quantityUnit, 'm³');
    expect(home.rmcListings.pagination.totalPages, 1);

    final search = SearchDataModel.fromJson({
      'products': const [
        {
          'productId': 'cement-1',
          'name': 'OPC 43 Grade',
          'categoryName': 'Cement',
        },
      ],
      'pagination': {'page': 1, 'limit': 10, 'total': 12, 'totalPages': 2},
      'rmcListings': rmcListings,
    });
    expect(search.products.single.name, 'OPC 43 Grade');
    expect(search.products.single.categoryName, 'Cement');
    expect(search.rmcListings.listings.single.name, 'Lucknow Ready-Mix Concrete');
    expect(
      rmcHasMore(
        pagination: search.pagination,
        itemCount: search.products.length,
      ),
      isTrue,
    );
    expect(
      rmcHasMore(
        pagination: search.rmcListings.pagination,
        itemCount: search.rmcListings.listings.length,
      ),
      isFalse,
    );

    final rmcOnly = SearchDataModel.fromJson({
      'products': const [],
      'rmcListings': rmcListings,
    });
    expect(rmcOnly.products, isEmpty);
    expect(rmcOnly.rmcListings.listings, isNotEmpty);
  });

  test('rmc notifications open request history', () {
    expect(
      NotificationConstants.opensRmcRequests(
        type: 'RMC_LEAD_SUCCESS',
        screen: '',
        redirectTo: '',
      ),
      isTrue,
    );
    expect(
      NotificationConstants.opensRmcRequests(
        type: 'INFO',
        screen: 'rmc_requests',
        redirectTo: null,
      ),
      isTrue,
    );
    expect(
      NotificationConstants.opensRmcRequests(
        type: 'INFO',
        screen: null,
        redirectTo: 'RMC_REQUESTS',
      ),
      isTrue,
    );
    expect(
      NotificationConstants.opensRmcRequests(type: 'ORDER_PLACED'),
      isFalse,
    );
  });
}
