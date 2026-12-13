# The agent-plugins tool: its unit tests pass, its --help lists every command token, and a dry run
# prints the nix command a token stands for, validating input names against flake.lock.
{
  pkgs,
  agent-plugins,
  ...
}:
pkgs.runCommand "check-agent-plugins-cli"
  {
    src = pkgs.lib.fileset.toSource {
      root = ../.;
      fileset = pkgs.lib.fileset.unions [
        ../flake.lock
        ../scripts
        ./test_agent_plugins.py
      ];
    };
    nativeBuildInputs = [
      pkgs.python3
      agent-plugins
    ];
  }
  ''
    PYTHONPATH="$src/scripts" python3 -m unittest discover -s "$src/tests" -p 'test_*.py' -v

    cp "$src/flake.lock" .
    help=$(agent-plugins --help)
    for token in build check fmt list update skills; do
      grep -qw "$token" <<<"$help" || { echo "--help lacks $token"; exit 1; }
    done

    printed=$(agent-plugins --dry-run update cc-safety-net-src 2>&1)
    [[ $printed == "+ nix flake update cc-safety-net-src" ]] || { echo "dry run printed: $printed"; exit 1; }
    if agent-plugins --dry-run update no-such-src 2>/dev/null; then
      echo "update accepted an input flake.lock lacks"; exit 1
    fi

    touch $out
  ''
