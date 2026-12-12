import 'package:pic_color/core/common/pagination/pagination.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PagedResponse.fromJson', () {
    test('parses Laravel meta shape', () {
      final page = PagedResponse.fromJson({
        'data': [
          {'id': 1},
          {'id': 2},
        ],
        'meta': {'current_page': 1, 'last_page': 3, 'total': 25},
      }, (j) => j['id'] as int);
      expect(page.items, [1, 2]);
      expect(page.hasMore, isTrue);
      expect(page.nextPage, 2);
      expect(page.total, 25);
    });

    test('parses flat shape with string numbers', () {
      final page = PagedResponse.fromJson({
        'items': [
          {'id': 9},
        ],
        'current_page': '2',
        'last_page': '2',
      }, (j) => j['id'] as int);
      expect(page.currentPage, 2);
      expect(page.hasMore, isFalse);
    });
  });

  group('AppPagingStateX', () {
    test('loading → appendPage → failed transitions', () {
      AppPagingState<int> s = PagingState();
      s = s.loading();
      expect(s.isLoading, isTrue);

      s = s.appendPage(
        const PagedResponse(items: [1, 2], currentPage: 1, lastPage: 2),
      );
      expect(s.items, [1, 2]);
      expect(s.nextIntPageKey, 2);
      expect(s.hasNextPage, isTrue);
      expect(s.isLoading, isFalse);

      s = s.loading().failed('errors.network');
      expect(s.error, 'errors.network');
      expect(s.items, [1, 2], reason: 'a failed next page keeps loaded items');

      s = s.appendPage(
        const PagedResponse(items: [3], currentPage: 2, lastPage: 2),
      );
      expect(s.hasNextPage, isFalse);
      expect(s.itemCount, 3);
    });

    test('updateWhere / removeWhere / prepend', () {
      AppPagingState<int> s = PagingState<int, int>().appendPage(
        const PagedResponse(items: [1, 2, 3], currentPage: 1, lastPage: 1),
      );
      s = s.updateWhere((i) => i == 2, (i) => 20);
      expect(s.items, [1, 20, 3]);
      s = s.removeWhere((i) => i == 3);
      expect(s.items, [1, 20]);
      s = s.prepend(0);
      expect(s.items, [0, 1, 20]);
      expect(PagingState<int, int>().prepend(7).items, [7]);
    });
  });
}
