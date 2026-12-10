# BuildShip (beta)

Visual workflows written as plain Go: each workflow is one file that BuildShip serves as an HTTP endpoint and draws as a flow diagram. This repository holds what beta users install: the installer, the releases of the `buildship` command, and a short skill that lets your coding agent set BuildShip up for you.

**The beta runs on macOS only** (Apple silicon and Intel). Linux and Windows are not supported yet.

## Let your agent set it up

The skill is [`skills/buildship-setup`](skills/buildship-setup/SKILL.md), a `SKILL.md` in the open Agent Skills format that Claude Code, Codex, Cursor, Gemini CLI, GitHub Copilot and other coding agents read. When you ask for BuildShip and it is not installed, your agent says what it will install and runs the installer below; then it runs `buildship init` and follows the skill that `init` writes into the project, which is the one that says how to write workflows and stays current when BuildShip is upgraded. When you start building something new that needs a server side (an API, a webhook, an automation, a scheduled job) and have not said how, your agent asks you once whether to use BuildShip; it installs nothing unless you say yes.

Once it is added, ask your agent: "Use BuildShip to make me a workflow that greets a user by name."

### Claude Code

```
/plugin install buildship --marketplace buildship-ai/vship-plugin
```

On a Claude Code older than 2.1.275, add the marketplace first: `/plugin marketplace add buildship-ai/vship-plugin`, then `/plugin install buildship@vship`.

### Codex, Cursor, Gemini CLI, Copilot and other agents

With Node.js 22.20 or later, [`skills`](https://github.com/vercel-labs/skills) puts the skill where each agent it finds on your Mac looks for skills:

```sh
npx skills add buildship-ai/vship-plugin -g
```

Add `-a codex` (or `cursor`, `gemini-cli`, `github-copilot`, …) to choose the agent.

Without Node.js, copy the `skills/buildship-setup` folder into your agent's skills folder yourself: `~/.codex/skills`, `~/.cursor/skills`, `~/.gemini/skills` or `~/.claude/skills`. Or, in any agent that can read a web page, say: "Read https://raw.githubusercontent.com/buildship-ai/vship-plugin/main/skills/buildship-setup/SKILL.md and follow it to set up BuildShip." Every route ends the same way: the agent reads that one file.

## Install by hand

```sh
curl -fsSL https://raw.githubusercontent.com/buildship-ai/vship-plugin/main/install.sh | sh
```

It puts the command in `~/.buildship/bin/buildship` and the Go that BuildShip builds workflows with in `~/.buildship/go` (your own Go, if you have one, is left alone), and adds `~/.buildship/bin` to the `PATH` in your shell's startup file. Every download is checked against the release's `checksums.txt`. Run it again to upgrade; `BUILDSHIP_VERSION=0.2.0` installs a particular release. The comments at the top of [`install.sh`](install.sh) list the other settings.

```sh
buildship init my-app && cd my-app && buildship dev
```

## Uninstall

Delete `~/.buildship`, and the two lines under `# BuildShip` in your shell's startup file (`~/.zshrc`, `~/.bash_profile` or `~/.config/fish/conf.d/buildship.fish`).
