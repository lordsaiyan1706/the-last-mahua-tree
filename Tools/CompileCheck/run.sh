#!/usr/bin/env bash
# Headless verification without the Unity Editor:
#   1. compiles Assets/Scripts (player + editor defines) and Assets/Editor against Unity
#      reference assemblies from NuGet and the Input System built from its package source;
#   2. runs the engine-independent NUnit tests (movement model) with dotnet test.
# This catches C# errors and logic regressions. It does NOT run Unity physics, scenes,
# serialization or rendering; those still need Play Mode in the Editor.
#
# Requirements: .NET 8 SDK (`dotnet`), curl, unzip, tar, network access to nuget.org and
# download.packages.unity.com. First run downloads ~60 MB into Tools/CompileCheck/.cache.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
CACHE="$HERE/.cache"
DOTNET="${DOTNET:-dotnet}"
command -v "$DOTNET" >/dev/null || DOTNET="$HOME/.dotnet/dotnet"
mkdir -p "$CACHE"

fetch_nupkg() { # id version
  local dir="$CACHE/$1"
  [ -d "$dir" ] && return
  curl -sSL -o "$CACHE/$1.nupkg" "https://api.nuget.org/v3-flatcontainer/$1/$2/$1.$2.nupkg"
  unzip -q -o "$CACHE/$1.nupkg" -d "$dir"
}
fetch_nupkg unityengine.modules 2021.3.33
fetch_nupkg unity3d.unityengine.ui 2018.3.5.1
fetch_nupkg unity3d.sdk 2021.1.14.1

IS_VER=1.11.2
if [ ! -d "$CACHE/inputsystem" ]; then
  curl -sSL -o "$CACHE/is.tgz" "https://download.packages.unity.com/com.unity.inputsystem/-/com.unity.inputsystem-$IS_VER.tgz"
  mkdir -p "$CACHE/inputsystem" && tar xzf "$CACHE/is.tgz" -C "$CACHE/inputsystem"
  # The NuGet uGUI reference is old; skip the UI-dependent plugin initialisation in this
  # scratch copy only (the real package is untouched in the Unity project).
  sed -i 's/^\(\s*\)UISupport.Initialize();/\1\/\/ UISupport.Initialize();/' "$CACHE/inputsystem/package/InputSystem/InputSystem.cs"
fi

export MAHUA_ROOT="$ROOT" MAHUA_CACHE="$CACHE"
echo "== Input System ($IS_VER) =="
"$DOTNET" build "$HERE/InputSystem.csproj" -nologo -v q -o "$CACHE/out/is" | grep -E "error|Warn|Error|->" | tail -4
echo "== Runtime (player defines) =="
"$DOTNET" build "$HERE/Runtime.csproj" -nologo -v q -o "$CACHE/out/runtime" | grep -E "error|Warn|Error|->" | tail -4
echo "== Runtime (editor defines) =="
"$DOTNET" build "$HERE/RuntimeEditor.csproj" -nologo -v q -o "$CACHE/out/runtime-editor" | grep -E "error|Warn|Error|->" | tail -4
echo "== Editor scripts =="
"$DOTNET" build "$HERE/Editor.csproj" -nologo -v q -o "$CACHE/out/editor" | grep -E "error|Warn|Error|->" | tail -4
echo "== Tests =="
"$DOTNET" test "$HERE/Tests.csproj" -nologo
