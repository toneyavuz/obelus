import 'assistant-program.dart';
import 'claude-program.dart';
import 'codex-program.dart';
import 'gemini-program.dart';

enum Assistant {
  claude(
    label: 'Claude',
    maker: 'Anthropic',
    programName: 'Claude Code',
    homepage: 'claude.com/claude-code',
    program: ClaudeProgram(),
  ),
  codex(
    label: 'Codex',
    maker: 'OpenAI',
    programName: 'Codex',
    homepage: 'openai.com/codex',
    program: CodexProgram(),
  ),
  gemini(
    label: 'Gemini',
    maker: 'Google',
    programName: 'Antigravity CLI',
    homepage: 'antigravity.google',
    program: GeminiProgram(),
  );

  const Assistant({
    required this.label,
    required this.maker,
    required this.programName,
    required this.homepage,
    required this.program,
  });

  final String label;
  final String maker;
  final String programName;
  final String homepage;
  final AssistantProgram program;
}
