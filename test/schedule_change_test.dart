import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rpl_flutter/features/petani/presentation/pages/petani_pages.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';
import 'package:rpl_flutter/features/shared/presentation/pages/feature_widgets.dart';

class ChangeRepository extends FeatureRepository {
  final List<JsonMap> requests = [];
  bool fail = false;
  @override
  Future<JsonMap> changeSchedule(JsonMap parameters) async {
    requests.add(parameters);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (fail) throw StateError('Conflict');
    return {
      'saved': parameters['p_confirm'],
      'revision': 'server-revision',
      'estimated_harvest_date': '2027-05-10',
      'moves': [
        {'id': 'pending', 'date': '2027-01-27'},
      ],
    };
  }
}

JsonMap changeFixture({String status = 'active', String basis = 'HST'}) => {
  'schedule': {
    'id': 'schedule',
    'status': status,
    'planting_date': '2027-01-15',
    'sowing_date': '2027-01-01',
    'lands': {'name': 'Blok A'},
    'variety_guidelines': {
      'basis': basis,
      'maturity_days': 110,
      'rice_varieties': {'name': 'Padi'},
    },
    'harvests': [
      {'estimated_harvest_date': '2027-05-05'},
    ],
  },
  'activities': [
    {
      'id': 'done',
      'name': 'Selesai',
      'status': 'done',
      'planned_date': '2027-01-16',
    },
    {
      'id': 'pending',
      'name': 'Pupuk',
      'status': 'not_started',
      'planned_date': '2027-01-22',
    },
  ],
};

Future<void> tapVisible(WidgetTester t, String label) async {
  final finder = find.text(label);
  if (finder.evaluate().isEmpty) {
    await t.scrollUntilVisible(finder, 200,
      scrollable: find.byType(Scrollable).first);
  }
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

void main() {
  test('Perubahan HST bergeser, HSS tetap dari semai', () {
    expect(
      estimatedDate('HST', 110, DateTime.utc(2027, 1, 20), null),
      DateTime.utc(2027, 5, 10),
    );
    expect(
      estimatedDate('HSS', 120, DateTime.utc(2027, 1, 20), DateTime.utc(2027)),
      DateTime.utc(2027, 5),
    );
  });
  testWidgets('Validasi, preview, batal konfirmasi, konflik dan reload', (
    t,
  ) async {
    final repo = ChangeRepository();
    int reloads = 0;
    await t.pumpWidget(
      MaterialApp(
        home: FeaturePage(
          title: 'Ubah',
          child: ScheduleChangeForm(
            data: changeFixture(basis: 'HSS'),
            repository: repo,
            onReload: () async {
              reloads++;
            },
          ),
        ),
      ),
    );
    await tapVisible(t, 'Tinjau perubahan');
    expect(repo.requests, isEmpty);
    await t.enterText(find.byType(TextField).at(0), '2027-01-20');
    await t.enterText(find.byType(TextField).at(1), '   ');
    await tapVisible(t, 'Tinjau perubahan');
    expect(repo.requests, isEmpty);
    await t.enterText(find.byType(TextField).at(1), 'Menunggu air');
    await tapVisible(t, 'Tinjau perubahan');
    expect(repo.requests.single['p_confirm'], false);
    expect(find.textContaining('Selesai, tetap'), findsOneWidget);
    await tapVisible(t, 'Simpan Perubahan');
    await tapVisible(t, 'Kembali');
    expect(repo.requests, hasLength(1));
    repo.fail = true;
    await tapVisible(t, 'Simpan Perubahan');
    await tapVisible(t, 'Konfirmasi');
    expect(repo.requests, hasLength(2));
    expect(repo.requests.last['p_expected_revision'], 'server-revision');
    expect(find.textContaining('Perubahan belum tersimpan'), findsOneWidget);
    expect(find.text('Simpan Perubahan'), findsNothing);
    await tapVisible(t, 'Muat ulang jadwal');
    expect(reloads, 1);
    expect(t.takeException(), isNull);
  });
  testWidgets('Siklus ditutup tidak menampilkan form', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: FeaturePage(
          title: 'Ubah',
          child: ScheduleChangeForm(
            data: changeFixture(status: 'cancelled'),
            repository: ChangeRepository(),
            onReload: () async {},
          ),
        ),
      ),
    );
    expect(find.byType(TextField), findsNothing);
  });
}
