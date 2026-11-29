---
name: buildship-setup
description: Install BuildShip on this Mac and start a BuildShip project. BuildShip is a framework for backend workflows written as Go files (workflows/*.bs.go) that it serves as HTTP endpoints and draws as flow diagrams. Use when the user asks for BuildShip by name (to install, set up or upgrade it, to start a BuildShip project, or to build a BuildShip workflow) and the buildship command is not installed or the current folder is not a BuildShip project yet. Do not use it for backend work the user did not ask to do with BuildShip. Inside a BuildShip project, read the project's own skill (.claude/skills/buildship/SKILL.md) before you write or change a workflow: it is the one that says how.
---

# Set up BuildShip

This skill gets the user from nothing to a BuildShip project their agent can work in. It does three things, in order: make sure BuildShip is installed, make sure there is a project, then hand over to the project's skill. It does not teach how to write workflows: every project has its own skill for that, which comes with the buildship that made it and stays current when buildship is upgraded.

## 1. Is BuildShip installed?

```sh
uname -s; command -v buildship || ls ~/.buildship/bin/buildship
```

- **Not on a Mac** (`uname -s` is not `Darwin`): stop and tell the user that BuildShip's beta runs on macOS only, and that Linux and Windows are not supported yet. Do not try to install it some other way.
- **Installed** (either command finds it): go to step 2. Use `~/.buildship/bin/buildship` by its full path when `buildship` alone is not found: the PATH of a shell that was open before the install does not have it.
- **Not installed**: install it as below.

### Installing

First tell the user, in one or two sentences, what will be installed, and only then run the installer:

> I'll install BuildShip: the `buildship` command in `~/.buildship/bin`, and the Go it builds workflows with (about 60 MB) in `~/.buildship/go`. It adds `~/.buildship/bin` to the PATH in your shell's startup file, and leaves any Go you already have alone.

```sh
curl -fsSL https://raw.githubusercontent.com/buildship-ai/vship-plugin/main/install.sh | sh
```

- This one command is the whole install. **Do not** install Go yourself (no `brew install go`, no download from go.dev), use `sudo`, or build buildship from source: BuildShip uses the Go in `~/.buildship/go`, which the installer puts there and checks.
- Every download is checked against the release's checksums. If the installer stops, show the user the line it printed and stop too: do not work around it.
- In the same session, call the command by its full path, `~/.buildship/bin/buildship`, or start each command with `export PATH="$HOME/.buildship/bin:$PATH";`. Check it with `~/.buildship/bin/buildship version`.

### When the user asked only to install it

Stop after the install, and tell them in one or two short lines that it worked and what comes next. Use plain words: the person may not be a programmer. For example:

> BuildShip is installed. Next you need a project to keep your workflows in. Shall I make one in this folder?

**Upgrading** is running the same installer again. Do that when the user asks to upgrade BuildShip, or when the project's skill or a buildship message says this buildship is too old for something.

## 2. Is there a project?

A BuildShip project is a folder with a `go.mod` and a `workflows/` folder of `*.bs.go` files.

- **The current folder is one**: go to step 3.
- **The user named a folder**, or the current folder is empty (apart from hidden files such as `.git`): set the project up there.
- **Otherwise** (the current folder holds other things): ask the user whether to add BuildShip to this folder or to make a new folder, and what to call it. `buildship init` in an existing folder adds what is missing and never overwrites a file that is there, but it does add `workflows/`, `packages/`, `triggers/`, a `go.mod` and other files.

```sh
buildship init my-app        # a new folder; or `buildship init` for the current one
```

`init` writes the starter workflow, the project's skill (`.claude/skills/buildship/SKILL.md`), an `AGENTS.md`, and `.claude/launch.json` for the dev server in Claude Desktop. Do not edit the skill it writes: buildship keeps it current, and stops doing so once it has been edited. What the project needs agents to know goes in `AGENTS.md`.

## 3. Hand over to the project's skill

Read `.claude/skills/buildship/SKILL.md` in the project, all of it, and follow it for everything from here: writing workflows, running `buildship check` and `buildship dev`, and showing the user the result. This holds for any coding agent: the file is an ordinary file you can read by its path, and the project's `AGENTS.md` points to it too. A skill that was written during this session may not be loaded by itself, so read the file rather than waiting for it to appear. It is long: if your tool cuts long output (a "truncated" note, or a cap on how much a command prints), read it in parts until you have read its last section, "Common mistakes". What you skip is missing from everything you do next.

The project's skill says what to tell the user once the project is made (under `init`): where to see their workflows, and what they can ask for next. If you installed BuildShip in this session, start with one line that it is installed.
