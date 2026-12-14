import 'package:build/build.dart';
import 'package:build_test/build_test.dart';
import 'package:logging/logging.dart';
import 'package:over_react/builder.dart';
import 'package:path/path.dart' as p;

/// Returns source for an `over_react.g.dart` part, generated in-memory by the over_react builder,
/// for a library with contents [librarySource] and path [libraryPath] .
///
/// [libraryPath] is only needed so the `part of` directive can point back to the right file, and
/// does not need to actually exist in the filesystem.
///
/// Throws if the builder emits any severe logs when [throwOnSevereLogs] is true (by default), since
/// severe errors likely mean something unexpected went wrong (e.g., Dart parse errors. bad boilerplate).
Future<String> generateOverReactPart({
  required String librarySource,
  required String libraryPath,
  bool throwOnSevereLogs = true,
}) async {
  const packageName = 'fake_package';
  final inputAsset = AssetId(packageName, libraryPath);
  final expectedOutputAssetId = AssetId(packageName, p.setExtension(libraryPath, '.over_react.g.dart'));

  final recordedLogs = <LogRecord>[];

  final TestBuilderResult buildResult;
  try {
    buildResult = await testBuilder(
      overReactBuilder(null),
      {inputAsset.toString(): librarySource},
      rootPackage: packageName,
      onLog: recordedLogs.add,
      // Keep outputs at the same paths as the input, so they can be read via expectedOutputAssetId.
      flattenOutput: true,
    );
  } catch(e, st) {
    throw Exception('Error running over_react builder:\n$e\n$st');
  }

  String loggerOutputString() => '\nLogger output:\n${recordedLogs.join('\n')}';

  if (throwOnSevereLogs && recordedLogs.any((l) => l.level == Level.SEVERE)) {
    throw Exception('Build contained severe error logs, and throwOnSevereErrors is true.${loggerOutputString()}');
  }

  if (buildResult.outputs.length != 1 || buildResult.outputs.single != expectedOutputAssetId) {
    throw Exception('Expected a single output of $expectedOutputAssetId, but actual outputs were: ${buildResult.outputs}.'
        '${loggerOutputString()}');
  }
  return buildResult.readerWriter.testing.readString(expectedOutputAssetId);
}
