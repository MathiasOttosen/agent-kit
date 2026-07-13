@AGENTS.md
@docs/agent/agent-operations.md
@docs/agent/agent-context.md
@docs/agent/design-context.md
@docs/agent/project-architecture.md

# Claude Code specifics
- Mode slash commands: /mode:deliberation, /mode:experimentation,
  /mode:solidification, /mode:maintenance, /mode:implementation.
- Deliberation mode: also enter Plan Mode (shift+tab) for hard enforcement.
- Godot MCP bridge: use only the allowlisted tool set (see .claude/settings.json);
  do not request additional bridge tools without flagging why.
<!-- BEGIN SUPERPOWERS PRECEDENCE (kit-managed within CLAUDE.md — edit this block in the kit's templates/CLAUDE.md, then run kit-sync.sh to propagate) -->
- Superpowers plugin precedence: an active Mode declaration governs process
  here. In Deliberation mode, do not auto-invoke superpowers' `brainstorming`
  skill — the Deliberation mode contract (`agent-operations.md` §5,
  `/mode:deliberation`) is already this project's venue for exploratory
  dialogue; invoke `brainstorming` only if asked for by name. Other
  superpowers skills (`systematic-debugging`, `test-driven-development`,
  `subagent-driven-development`, etc.) keep their normal auto-invoke behavior
  in their usual modes.
<!-- END SUPERPOWERS PRECEDENCE -->
