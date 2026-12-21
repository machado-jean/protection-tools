// PostToolUse hook for Edit and Write (.claude/settings.json).
//
// Poka-yoke step of the PDCA workflow: runs `dart analyze` only on the Dart
// file that was just edited, so an analyzer problem shows up right away
// instead of in the Check step. On failure it exits with code 2, which shows
// the output on stderr to Claude; the edit itself is kept. Files outside lib/
// and test/, non-Dart files, missing files and a missing Dart SDK are ignored
// (exit 0). Adapted from the ChronoProject ESLint hook.
import { existsSync, readFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import path from "node:path";

const MAX_LINES = 40;

export function lintTarget(filePath, projectDir) {
  if (typeof filePath !== "string" || filePath === "") return null;
  const relative = path.relative(projectDir, path.resolve(projectDir, filePath));
  if (relative.startsWith("..") || path.isAbsolute(relative)) return null;
  const normalized = relative.split(path.sep).join("/");
  if (!/^(lib|test)\//.test(normalized)) return null;
  if (!normalized.endsWith(".dart")) return null;
  return normalized;
}

function main() {
  let payload;
  try {
    payload = JSON.parse(readFileSync(0, "utf8"));
  } catch {
    process.exit(0);
  }
  const projectDir = process.env.CLAUDE_PROJECT_DIR || process.cwd();
  const target = lintTarget(payload?.tool_input?.file_path, projectDir);
  if (target === null || !existsSync(path.join(projectDir, target))) process.exit(0);

  // `dart` is a .bat on Windows, so it needs a shell to be found on PATH.
  const result = spawnSync("dart", ["analyze", "--fatal-infos", target], {
    cwd: projectDir,
    encoding: "utf8",
    shell: process.platform === "win32",
  });
  // 9009 is cmd.exe's "command not found": treat a missing SDK as a skip.
  if (result.error || result.status === null || result.status === 9009) process.exit(0);
  if (result.status === 0) process.exit(0);

  const output = `${result.stdout ?? ""}${result.stderr ?? ""}`.trim().split(/\r?\n/);
  const shown = output.slice(0, MAX_LINES).join("\n");
  const more = output.length > MAX_LINES ? `\n(+${output.length - MAX_LINES} linhas)` : "";
  process.stderr.write(`dart analyze encontrou problemas em ${target}; corrija antes de seguir:\n${shown}${more}\n`);
  process.exit(2);
}

if (process.argv[1]?.endsWith("lint-edited.mjs")) {
  main();
}
