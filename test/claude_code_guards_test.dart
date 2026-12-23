import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Mantém as travas do Claude Code funcionando, e não só escritas.
void main() {
  final hasNode = _hasNode();
  final skip = hasNode ? false : 'Node.js não encontrado';

  for (final command in [
    'git status --short',
    'git diff --color-moved=zebra main...HEAD -- lib/main.dart',
    'git --no-pager show HEAD',
  ]) {
    test('permite ao revisor: $command', () async {
      expect(await _runCommand(command), 0);
    }, skip: skip);
  }

  for (final command in [
    'git push',
    'git log; git push',
    'git log (Remove-Item x)',
    r'git log $(rm x)',
    'git diff > x',
    'git diff --output=x',
    'git diff "--output=x"',
    'git -c core.pager=x log',
    'git diff --ext-diff',
  ]) {
    test('bloqueia ao revisor: $command', () async {
      expect(await _runCommand(command), 2);
    }, skip: skip);
  }

  test('bloqueia entrada ilegível', () async {
    expect(await _exitCode('not json'), 2);
  }, skip: skip);

  test('nega force-push em qualquer posição', () {
    final settings =
        jsonDecode(File('.claude/settings.json').readAsStringSync())
            as Map<String, dynamic>;
    final permissions = settings['permissions'] as Map<String, dynamic>;
    final rules = (permissions['deny'] as List).cast<String>();
    bool isDenied(String call) => rules.any((rule) {
          final pattern = rule.split('*').map(RegExp.escape).join('.*');
          return RegExp('^$pattern\$').hasMatch(call);
        });

    for (final tool in ['Bash', 'PowerShell']) {
      for (final command in [
        'git push --force',
        'git push -f origin x',
        'git push origin x --force',
        'git push origin x --force-with-lease',
        'git push origin +x',
      ]) {
        expect(isDenied('$tool($command)'), isTrue, reason: command);
      }
      expect(isDenied('$tool(git push -u origin feat/x)'), isFalse);
    }
  });
}

bool _hasNode() {
  try {
    return Process.runSync('node', ['--version']).exitCode == 0;
  } on ProcessException {
    return false;
  }
}

Future<int> _runCommand(String command) => _exitCode(
      jsonEncode({
        'tool_input': {'command': command},
      }),
    );

Future<int> _exitCode(String input) async {
  final process = await Process.start('node', [
    '.claude/hooks/readonly-git.mjs',
  ]);
  process.stdin.write(input);
  await process.stdin.close();
  await Future.wait([
    process.stdout.drain<void>(),
    process.stderr.drain<void>(),
  ]);
  return process.exitCode;
}
