import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

void main() {
  group('Supabase Keep-Alive & Backup Workflow YAML Validation', () {
    test(
      '.github/workflows/supabase-keepalive.yml is valid YAML and contains required steps',
      () {
        final file = File('.github/workflows/supabase-keepalive.yml');
        expect(file.existsSync(), isTrue);

        final yamlString = file.readAsStringSync();
        final dynamic doc = loadYaml(yamlString);

        expect(doc, isA<YamlMap>());
        final map = doc as YamlMap;

        // Verify triggers
        expect(map['name'], equals('Supabase Keep-Alive & Backup'));
        final on = map['on'] as YamlMap;
        expect(on.containsKey('schedule'), isTrue);
        expect(on.containsKey('workflow_dispatch'), isTrue);

        final schedule = on['schedule'] as YamlList;
        expect(schedule.isNotEmpty, isTrue);
        final cronEntry = schedule.first as YamlMap;
        expect(cronEntry['cron'], equals('0 4 */3 * *'));

        // Verify jobs and steps
        final jobs = map['jobs'] as YamlMap;
        expect(jobs.containsKey('keepalive-and-backup'), isTrue);

        final job = jobs['keepalive-and-backup'] as YamlMap;
        final steps = job['steps'] as YamlList;
        expect(steps.length, greaterThanOrEqualTo(5));

        final allStepsText = yamlString;
        expect(allStepsText, contains('secrets.SUPABASE_URL'));
        expect(allStepsText, contains('secrets.SUPABASE_ANON_KEY'));
        expect(allStepsText, contains('secrets.SUPABASE_DB_URL'));
        expect(allStepsText, contains('secrets.BACKUP_PASSPHRASE'));
        expect(allStepsText, contains('pg_dump'));
        expect(allStepsText, contains('gpg --symmetric'));
        expect(allStepsText, contains('actions/upload-artifact@v4'));
      },
    );
  });
}
