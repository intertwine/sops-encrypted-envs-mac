#!/usr/bin/env bash
set -euo pipefail

mode="symlink"
install_codex=1
install_claude=1
uninstall=0
dry_run=0

usage() {
  cat >&2 <<'USAGE'
Usage: scripts/install.sh [--copy|--symlink] [--codex-only|--claude-only] [--uninstall] [--dry-run]

Installs the sops-age-env-migration skill for Codex and/or Claude.

Defaults:
  --symlink
  install into both Codex and Claude skill directories

Environment overrides:
  CODEX_HOME   default: ~/.codex
  CLAUDE_HOME  default: ~/.claude
USAGE
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --copy) mode="copy" ;;
    --symlink) mode="symlink" ;;
    --codex-only)
      install_codex=1
      install_claude=0
      ;;
    --claude-only)
      install_codex=0
      install_claude=1
      ;;
    --uninstall) uninstall=1 ;;
    --dry-run) dry_run=1 ;;
    -h|--help) usage; exit 0 ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      usage
      exit 2
      ;;
  esac
  shift
done

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_skill="$repo_root/skills/sops-age-env-migration"

if [ ! -f "$source_skill/SKILL.md" ]; then
  printf 'Skill not found: %s\n' "$source_skill" >&2
  exit 1
fi

show_cmd() {
  printf '+'
  for arg in "$@"; do
    printf ' %q' "$arg"
  done
  printf '\n'
}

run() {
  show_cmd "$@"
  if [ "$dry_run" -eq 0 ]; then
    "$@"
  fi
}

install_one() {
  target_root="$1"
  target="$target_root/skills/sops-age-env-migration"
  action='Installed'
  if [ "$dry_run" -eq 1 ]; then
    action='Would install'
  fi

  run mkdir -p "$target_root/skills"
  if [ -e "$target" ] || [ -L "$target" ]; then
    run rm -rf "$target"
  fi

  case "$mode" in
    copy) run cp -R "$source_skill" "$target" ;;
    symlink) run ln -s "$source_skill" "$target" ;;
  esac

  printf '%s %s -> %s\n' "$action" "$source_skill" "$target"
}

remove_one() {
  target_root="$1"
  target="$target_root/skills/sops-age-env-migration"
  action='Removed'
  if [ "$dry_run" -eq 1 ]; then
    action='Would remove'
  fi

  if [ -e "$target" ] || [ -L "$target" ]; then
    run rm -rf "$target"
    printf '%s %s\n' "$action" "$target"
  else
    printf 'Already absent: %s\n' "$target"
  fi
}

if [ "$install_codex" -eq 1 ]; then
  codex_root="${CODEX_HOME:-$HOME/.codex}"
  if [ "$uninstall" -eq 1 ]; then
    remove_one "$codex_root"
  else
    install_one "$codex_root"
  fi
fi

if [ "$install_claude" -eq 1 ]; then
  claude_root="${CLAUDE_HOME:-$HOME/.claude}"
  if [ "$uninstall" -eq 1 ]; then
    remove_one "$claude_root"
  else
    install_one "$claude_root"
  fi
fi

if [ "$dry_run" -eq 1 ]; then
  printf '\nDry run only. Re-run without --dry-run to apply changes.\n'
elif [ "$uninstall" -eq 1 ]; then
  printf '\nNext: restart Codex or Claude if they were already running.\n'
else
  printf '\nNext: run ./scripts/validate-local and then try ./scripts/audit-envs /path/to/repo.\n'
fi
