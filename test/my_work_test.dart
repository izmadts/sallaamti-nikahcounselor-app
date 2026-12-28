import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matchmaker_app/features/auth/domain/app_user.dart';
import 'package:matchmaker_app/features/clients/data/client_repository.dart';
import 'package:matchmaker_app/features/clients/presentation/client_list_screen.dart';
import 'package:matchmaker_app/features/dashboard/presentation/my_work_card.dart';

// 29 Dec 2026: "My work" numbers open their clients; chips show counts;
// customer service gets the Verify queue.
void main() {
  test('a My work number is carried as a list filter', () {
    final f = ClientRepository.metricFilter('verified', 'this_week');
    expect(f, '__m:verified:this_week::');
    expect(ClientRepository.isMetricFilter(f), isTrue);
    expect(ClientRepository.isMetricFilter(ClientRepository.dueFilter), isFalse);
    expect(ClientRepository.metricFilter('given', 'custom', from: '2026-12-01', to: '2026-12-10'), '__m:given:custom:2026-12-01:2026-12-10');
  });

  test('chips read their counts from the list stats', () {
    const s = ClientListState(stats: {
      'all': 12,
      'follow_ups_due': 3,
      'today_assigned': 2,
      'today_changed': 1,
      'by_status': {'new': 5},
    });
    expect(s.countFor(''), 12);
    expect(s.countFor(ClientRepository.dueFilter), 3);
    expect(s.countFor(ClientRepository.todayAssignedFilter), 2);
    expect(s.countFor('new'), 5);
    expect(s.countFor('verified'), 0);
    // Older backend: no counts at all.
    expect(const ClientListState().countFor('new'), isNull);
  });

  test('customer service flag and colours from the server', () {
    final u = AppUser.fromJson({'id': 1, 'name': 'CR', 'roles': ['matchmaker'], 'is_csr': true});
    expect(u.isCsr, isTrue);
    expect(AppUser.fromJson(u.toJson()).isCsr, isTrue);
    expect(AppUser.fromJson({'id': 2, 'name': 'NC', 'roles': ['matchmaker']}).isCsr, isFalse);
    expect(hexColor('#059669', Colors.black), const Color(0xFF059669));
    expect(hexColor(null, Colors.black), Colors.black);
  });
}
