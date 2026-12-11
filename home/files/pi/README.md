# Pi subagent setup

This configuration vendors Pi's subagent example from `@earendil-works/pi-coding-agent` 1.8.0:

- Upstream source: <https://github.com/earendil-works/pi/tree/v1.8.0/packages/coding-agent/examples/extensions/subagent>
- The upstream MIT license is included in [`UPSTREAM-LICENSE`](UPSTREAM-LICENSE).

Home Manager links the extension, agent definitions, and prompt templates into `~/.pi/agent`. The extension is discovered automatically; restart Pi or run `/reload` after activating the Home Manager configuration.

## Use

The `subagent` tool supports one agent, parallel tasks, and sequential chains. The included prompts are `/implement`, `/scout-and-plan`, and `/implement-and-review`. The `/implement` prompt is separate from the `/skill:implement` skill command.

Child Pi processes have isolated conversation context, but they are **not** an OS security sandbox and have the permissions of the parent process. Project-local agents are excluded by default; requesting them requires an explicit scope and normally a confirmation. The tool waits for its child processes to finish - it does not provide fire-and-forget background jobs.

Agent definitions omit model overrides, so child processes inherit the active session model and thinking level. The scout, planner, and reviewer have restricted tool lists; the worker has Pi's default tools.

## Updating the vendored example

When updating Pi, compare this directory with the `examples/extensions/subagent` directory in the installed `@earendil-works/pi-coding-agent` package. Review upstream changes before copying them here, preserve the local model-inheritance configuration in the agent definitions, and update the version and source link above.
