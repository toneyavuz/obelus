import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../setting/setting-store.dart';

typedef StartConversation = Future<Conversation> Function(
  Assistant assistant,
  ConversationSetup setup,
);

final startConversationProvider = Provider<StartConversation>(
  (ref) =>
      (assistant, setup) => assistant.program.start(setup),
);

final programsProvider = FutureProvider<Map<Assistant, String>>((ref) async {
  final paths = await Future.wait([
    for (final assistant in Assistant.values) findProgram(assistant.program),
  ]);
  return {for (final (index, path) in paths.indexed) Assistant.values[index]: ?path};
});

final assistantProvider = Provider<Assistant>((ref) {
  final chosen = ref.watch(settingsProvider.select((settings) => settings.assistant));
  final programs = ref.watch(programsProvider).value ?? const {};
  return chosen ?? Assistant.values.where(programs.containsKey).firstOrNull ?? Assistant.claude;
});

final loginProvider = FutureProvider.family<Login?, Assistant>((ref, assistant) async {
  final program = (await ref.watch(programsProvider.future))[assistant];
  return program == null ? null : assistant.program.readLogin(program);
});

final modelsProvider = FutureProvider.family<List<AssistantModel>, Assistant>((
  ref,
  assistant,
) async {
  final program = (await ref.watch(programsProvider.future))[assistant];
  final hasPlan = await ref.watch(
    loginProvider(assistant).selectAsync((login) => login is PlanLogin),
  );
  if (program == null || !hasPlan) return const [];
  return assistant.program.readModels(program);
});

final chosenModelProvider = FutureProvider.family<String?, Assistant>((ref, assistant) async {
  final chosen = ref.watch(settingsProvider.select((settings) => settings.models[assistant]));
  final ids = [
    for (final AssistantModel(:id) in await ref.watch(modelsProvider(assistant).future)) id,
  ];
  return ids.contains(chosen) ? chosen : ids.firstOrNull;
});
