{ config, ... }:
let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
  link = repoPath: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/files/${repoPath}";
in {
  # AGENTS.md file linkage to the configured agent harnesses
  home.file.".copilot/copilot-instructions.md".source = link "AGENTS.md";
  home.file.".pi/agent/AGENTS.md".source = link "AGENTS.md";
  # Maps commit email -> signing pubkey so local `git log --show-signature` and
  # `git verify-commit` can validate our own SSH-signed commits. Public key
  # material only (safe to commit). Same on every host since they share the key.
  home.file.".config/git/allowed_signers".source = link "git/allowed_signers";
  home.file.".config/wezterm/wezterm.lua".source = link "wezterm/wezterm.lua";
  # Only references key files (~/.ssh/**); the keys themselves are not tracked.
  home.file.".ssh/config".source = link "ssh/config";

  # Pi's subagent extension and its user-level agent/workflow resources.
  home.file = {
    ".pi/agent/extensions/subagent/index.ts".source = link "pi/agent/extensions/subagent/index.ts";
    ".pi/agent/extensions/subagent/agents.ts".source = link "pi/agent/extensions/subagent/agents.ts";
    ".pi/agent/agents/scout.md".source = link "pi/agent/agents/scout.md";
    ".pi/agent/agents/planner.md".source = link "pi/agent/agents/planner.md";
    ".pi/agent/agents/reviewer.md".source = link "pi/agent/agents/reviewer.md";
    ".pi/agent/agents/worker.md".source = link "pi/agent/agents/worker.md";
    ".pi/agent/prompts/implement.md".source = link "pi/agent/prompts/implement.md";
    ".pi/agent/prompts/implement-and-review.md".source = link "pi/agent/prompts/implement-and-review.md";
    ".pi/agent/prompts/scout-and-plan.md".source = link "pi/agent/prompts/scout-and-plan.md";
  };
}
