# Source this file from installers. Exports CXXFLAGS on macOS when the active SDK
# lacks libc++ headers such as <climits> (macOS 26 SDK dropped them). node-gyp then
# fails to build better-sqlite3. Falls back to the newest CLT SDK that still has them.
native_build_env() {
  [[ "$(uname -s)" == "Darwin" ]] || return 0
  local sdk_dir=/Library/Developer/CommandLineTools/SDKs sdk="" s
  if printf '#include <climits>\n' | clang++ -x c++ -fsyntax-only - >/dev/null 2>&1; then return 0; fi
  [[ -d "$sdk_dir" ]] || return 0
  for s in $(ls -1 "$sdk_dir" 2>/dev/null | grep -E '^MacOSX.*\.sdk$' | sort -rV); do
    if [[ -f "$sdk_dir/$s/usr/include/c++/v1/climits" ]]; then sdk="$s"; break; fi
  done
  if [[ -n "$sdk" ]]; then
    export CXXFLAGS="${CXXFLAGS:-} -isystem $sdk_dir/$sdk/usr/include/c++/v1"
    echo "==> macOS SDK lacks C++ headers; building natives against $sdk"
  fi
  return 0
}
