# BuildShip (beta)

**Your coding agent writes the backend in plain Go. You read it as a flow diagram.**

Each workflow is one Go file that BuildShip serves as an HTTP endpoint and draws as a flow. This is the beta of the new [BuildShip](https://buildship.com), rebuilt for coding agents.

> The beta runs on **macOS only** (Apple silicon and Intel). Linux and Windows are not supported yet.

## Why BuildShip?

Agents write code faster than anyone can review it. BuildShip lets you see what yours built without reading every line.

- **The code is the diagram.** Each step's comment becomes a card in the flow, so the diagram can't drift from what runs.
- **Every run is recorded.** See what went in and out of each step, with no logging code to write.
- **It's ordinary Go.** A project builds into one program that you can host yourself or deploy to BuildShip.

```go
// Step: Is the name missing? - The caller is told how to ask.
if input.Name == "" {
	return buildship.Errorf(http.StatusBadRequest, `send a JSON body like {"name": "Ada"}`)
}
```

**Use it for** APIs, webhooks, scheduled jobs, automations and AI features. **Look elsewhere for** front ends, one-off scripts, or a project that already has a backend you're happy with.

## Quick start

You don't need an account, or Go installed.

**1. Install BuildShip**

```sh
curl -fsSL https://raw.githubusercontent.com/buildship-ai/vship-plugin/main/install.sh | sh
```

**2. Open a new terminal, then create a project and start it**

```sh
buildship init my-app && cd my-app && buildship dev
```

**3. Open the address it prints**, usually <http://localhost:3000/_buildship/>, to see the starter workflow as a flow. To call it:

```sh
curl -X POST http://localhost:3000/hello -d '{"name": "Ada"}'
```

**4. Open `my-app` in your coding agent and ask for what you need**, such as "Add a workflow that saves sign-ups from a form." The project comes with instructions that teach your agent how to write workflows.

## Install from your coding agent

Prefer to let your agent do the setup? Add this plugin, then ask: **"Use BuildShip to make me a workflow that greets a user by name."**

**Claude Code**

```
/plugin install buildship --marketplace buildship-ai/vship-plugin
```

**Codex**

```sh
codex plugin marketplace add buildship-ai/vship-plugin
codex plugin add buildship@vship
```

**Cursor**: in **Settings → Plugins**, paste `https://github.com/buildship-ai/vship-plugin` and add BuildShip.

**GitHub Copilot CLI**

```sh
copilot plugin marketplace add buildship-ai/vship-plugin
copilot plugin install buildship@vship
```

**Google Antigravity**: in **Customizations → Plugins**, choose **Install from URL** and enter `https://github.com/buildship-ai/vship-plugin`.

**Gemini CLI and other agents** (needs Node.js 22.20 or later)

```sh
npx skills add buildship-ai/vship-plugin -g
```

The plugin holds one [setup skill](skills/buildship-setup/SKILL.md). It installs BuildShip, creates a project, then hands over to that project's own instructions. It may also suggest BuildShip once when you start building a new backend, and it installs nothing unless you say yes.

## Go live

- **On BuildShip:** choose **Save and deploy** in the app, or ask your agent to deploy. You'll need to sign in.
- **On your own servers:** `buildship build -o host` builds your project into a single Linux program. Set `PORT` and your keys as environment variables, then run it.

## Update

Run the install command again to update BuildShip. To update the plugin:

| Agent | Command |
|---|---|
| Claude Code | `claude plugin marketplace update vship && claude plugin update buildship@vship` |
| Codex | `codex plugin marketplace upgrade vship` |
| Copilot CLI | `copilot plugin update buildship@vship` |
| `npx skills` | `npx skills update buildship-setup -g` |

## What the installer changes

It puts the `buildship` command and its own copy of Go in `~/.buildship`, and adds `~/.buildship/bin` to your `PATH`. Any Go you already have is left alone, and every download is checked against the release's checksums. [`install.sh`](install.sh) lists the optional settings.

**To uninstall,** delete `~/.buildship` and the lines under `# BuildShip` in your shell's startup file (`~/.zshrc`, `~/.bash_profile` or `~/.config/fish/conf.d/buildship.fish`).

## License

This repository is licensed under [Apache 2.0](LICENSE).
