import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/client_store.dart';

void main() {
  test('slug makes a safe client id', () {
    expect(ClientStore.slug('J&J Contractor'), 'j-j-contractor');
    expect(ClientStore.slug('!!!'), 'client');
  });

  test('interview is saved, listed, remembered and given to bots', () async {
    final tmp = await Directory.systemTemp.createTemp('bizbot_test');
    addTearDown(() => tmp.delete(recursive: true));
    final store = ClientStore(tmp);

    final answers = <String, Object>{
      'name': 'J&J Contractor',
      'type': 'Pest control',
      'services': 'Standard treatment \$150-\$250',
      'area': 'South Central Louisiana',
      'tasks': <String>['Quotes and customer messages'],
      'quoteGate': 'Yes, I approve each one',
      'apptGate': 'Yes, I approve each one',
      'hours': '2 hours',
      'contact': 'jj@example.com',
    };
    final team = <Map<String, Object>>[
      {
        'key': 'cust',
        'name': 'Customer Engagement Bot',
        'duties': <String>['Draft quotes'],
        'gates': <String>['Quotes need your approval before sending'],
      },
    ];

    final id = await store.saveInterview(answers: answers, team: team);
    expect(id, 'j-j-contractor');
    expect(await store.activeClientId(), id);

    final list = await store.listClients();
    expect(list.length, 1);
    expect(list.first.name, 'J&J Contractor');

    await store.addNote(id, 'Prefers texts after 5pm');
    await store.logEvent(id, 'cust', 'Quote drafted');
    final ctx = await store.botContext(id, 'cust');
    expect(ctx, contains('J&J Contractor'));
    expect(ctx, contains('Draft quotes'));
    expect(ctx, contains('Prefers texts after 5pm'));
    expect(ctx, contains('Quote drafted'));

    // Redoing the interview keeps earlier history.
    await store.saveInterview(answers: answers, team: team);
    final mem = await store.loadMemory(id);
    expect((mem!['events'] as List).length, 3);
    expect((mem['notes'] as List).length, 1);
  });
}
