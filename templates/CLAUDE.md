@AGENTS.md
@docs/agent/agent-operations.md
@docs/agent/agent-context.md
@docs/agent/project-architecture.md

# Claude Code specifics
- Mode slash commands: /mode:deliberation, /mode:experimentation,
  /mode:solidification, /mode:maintenance, /mode:implementation.
- Deliberation mode: also enter Plan Mode (shift+tab) for hard enforcement.
- Godot MCP bridge: use only the allowlisted tool set (see .claude/settings.json);
  do not request additional bridge tools without flagging why.
