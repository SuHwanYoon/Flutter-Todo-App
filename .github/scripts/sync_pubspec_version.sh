#!/usr/bin/env bash
set -euo pipefail

VERSION_NAME="${1:-}"
BUILD_NUMBER="${2:-}"
if [ -z "$VERSION_NAME" ] || [ -z "$BUILD_NUMBER" ]; then
  echo "Missing version or build number; skipping pubspec sync."
  exit 0
fi

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"

for attempt in 1 2 3; do
  git pull --rebase --autostash origin main
  changed=$(ruby -e '
    path = "pubspec.yaml"
    content = File.read(path)
    cur_line = content[/^version:\s*([^\s#]+)/, 1]
    cur_ver, cur_build = cur_line.split("+", 2)
    input_ver = ARGV[0].strip
    target_ver = Gem::Version.new(input_ver) >= Gem::Version.new(cur_ver) ? input_ver : cur_ver
    target_build = [ARGV[1].to_i, cur_build.to_i].max
    new_value = "#{target_ver}+#{target_build}"
    if cur_line == new_value
      puts "unchanged"
    else
      updated = content.sub(/^version:\s*[^\s#]+/, "version: #{new_value}")
      File.write(path, updated)
      puts "updated:#{new_value}"
    end
  ' "$VERSION_NAME" "$BUILD_NUMBER")

  if [ "$changed" = "unchanged" ]; then
    echo "pubspec.yaml already up to date."
    exit 0
  fi

  new_ver="${changed#updated:}"
  git add pubspec.yaml
  if git diff --cached --quiet; then
    exit 0
  fi
  git commit -m "chore(release): sync pubspec version to $new_ver [skip ci]"
  if git push origin HEAD:main; then
    echo "Synced pubspec.yaml to $new_ver"
    exit 0
  fi

  git reset --hard HEAD~1
  echo "Concurrent push detected (attempt $attempt); retrying..."
done

echo "::error::Failed to push pubspec.yaml update after 3 attempts"
exit 1
