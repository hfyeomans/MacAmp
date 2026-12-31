#!/bin/bash
set -euo pipefail

command -v git >/dev/null
command -v swiftlint >/dev/null
root=$(cd "$(dirname "$0")/.." && pwd)
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
cd "$scratch"
git init -q --template=
git config core.hooksPath /dev/null
cp "$root/.swiftlint.yml" .
mkdir -p MacAmpApp
source_file='MacAmpApp/Éditeur panel.swift'
printf '%s\n' 'let text = "// Legacy: quoted example"' > "$source_file"
git add -f .swiftlint.yml "$source_file"

expect_rejection() {
    if "$root/.githooks/pre-commit" > result 2>&1 || ! grep -Fq -- "$1" result; then
        cat result >&2
        echo "Expected rejection for $1" >&2
        exit 1
    fi
}

"$root/.githooks/pre-commit"
printf '%s\n' 'let value: Int? = nil' 'let forced = value!' > source.txt
git add -f source.txt
git -c user.name=Test -c user.email=test@example.invalid -c commit.gpgsign=false commit -qm fixture
git mv source.txt MacAmpApp/Check.swift
expect_rejection '(force_unwrapping)'
git mv MacAmpApp/Check.swift source.txt

printf '// %s: unfinished\n' 'TODO' > "$source_file"
git add "$source_file"
printf '%s\n' 'let value = 1' > "$source_file"
expect_rejection '(todo)'
git add "$source_file"
printf '%s\n' '// Deprecated: only in the working tree' > "$source_file"
"$root/.githooks/pre-commit"
git add "$source_file"
expect_rejection '(retired_code_marker)'
printf '%s\n' '// Legacy' > "$source_file"
git add "$source_file"
expect_rejection '(retired_code_marker)'
printf '%s\n' 'let value = 1' > "$source_file"
git add "$source_file"
mkdir -p MacAmpApp.xcodeproj
touch MacAmpApp.xcodeproj/contents.xcworkspacedata
git add -f MacAmpApp.xcodeproj
expect_rejection 'Generated Xcode project files'
git rm -q --cached -r MacAmpApp.xcodeproj
touch project.pbxproj
git add -f project.pbxproj
expect_rejection 'Generated Xcode project files'
echo 'Pre-commit fixtures passed.'
