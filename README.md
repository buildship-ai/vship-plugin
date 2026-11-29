# BuildShip (beta)

Visual workflows written as plain Go: each workflow is one file that BuildShip serves as an HTTP endpoint and draws as a flow diagram. This repository holds what beta users install: the installer, the releases of the `buildship` command, and the Claude Code plugin that lets your agent set BuildShip up for you.

**The beta runs on macOS only** (Apple silicon and Intel). Linux and Windows are not supported yet.

## Let your agent set it up (Claude Code)

Add the plugin, then ask Claude for BuildShip: "Use BuildShip to make me a workflow that greets a user by name."

```
/plugin install buildship --marketplace buildship-ai/vship-plugin
```

On a Claude Code older than 2.1.275, add the marketplace first: `/plugin marketplace add buildship-ai/vship-plugin`, then `/plugin install buildship@vship`.

The plugin holds one short skill, `buildship:setup`. When you ask for BuildShip and it is not installed, Claude says what it will install and runs the installer below; then it runs `buildship init` and follows the skill that `init` writes into the project, which is the one that says how to write workflows and stays current when BuildShip is upgraded. It does nothing for backend work you did not ask to do with BuildShip.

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
