# Pi configuration

This directory holds the Pi configuration templates, verified against Pi 1.8.0 with Node.js 24.14.1 and npm 11.11.0. Pi 1.8.0 requires Node.js 22.19 or newer.

## Install and update

Select **Install config files?** in `install.sh`. Stow installs Neovim and the other linked dotfiles. That step runs `pi/install.sh`, which you can also run on its own with `bash pi/install.sh` from the repo root. The helper creates individual symlinks for `settings.json` and each profile’s `settings.json` and `APPEND_SYSTEM.md` inside real agent directories. It converts existing regular files to symlinks when their contents match the repo and preserves local edits. It also migrates the old agent-directory symlink when it points to this checkout.

Pi's managed launcher and release, packages, credentials, sessions, and generated state belong in the home directory. The dotfiles installer only sets up configuration. Install or restore the Pi executable separately using an approved upstream installation method.

Changes that Pi saves to a linked settings file appear in the checkout. The installer also links `pi-footer.json` into the Interactive agent's `extensions/` directory. Repo edits to linked settings and instructions take effect when Pi restarts or reloads. To roll back a linked config change, restore the previous version in the checkout.

```sh
pi --offline --no-approve --list-models
pi --offline --no-approve --no-mcp --no-session
PI_OFFLINE=1 pi list
```

`--agent-dir` overrides `PI_CODING_AGENT_DIR` and the default `~/.pi/agent`. `--offline` skips startup network operations. Sending a prompt may still use the selected provider. Use `/login` for OAuth or supply an API key through the provider's environment variable, such as `DEEPSEEK_API_KEY`. Use `--no-session` for ephemeral runs or set `PI_CODING_AGENT_SESSION_DIR` to an absolute path outside the checkout.

Git excludes all Pi runtime state by default, including `auth.json`, sessions, model catalogs, dependency directories, logs, and caches. If versioned resources are added later, explicitly allowlist those paths. Preferences and package commands can modify the linked `settings.json`. Review the diff before staging it. Use exact npm versions or Git commit refs for approved packages. Review dependency changes before any future install or update.

## Native baseline

The settings enable additive Code Mode beside `read`, `bash`, `edit`, and `write`. Code Mode can discover deferred tools, call tools concurrently, and filter results before returning them to the model. Its default declaration budget is 3,000 estimated tokens. Code Mode-only changes how tools are presented. Use explicit exclusions and disable unwanted resource discovery for reduced-capability sessions. A tool's absence from the direct prompt alone does not establish that Code Mode cannot call it.

The four notices cover cache misses, cache-warming costs if warming is enabled later, compaction costs, and dropped reasoning. Active cache warming is off to avoid extra baseline requests. Native retry remains at its defaults of three agent-level retries, a two-second initial backoff, and zero provider-level retries.

Pi's footer and `/session` show model, thinking level, context and usage. The RPC `get_session_stats` command reports message and tool-call counts, tokens, cache reads and writes, and estimated cost. Session records contain per-reply usage and compaction entries. These values are separate from subscription windows and quota. Retry behavior and token savings have not been measured.

Interactive Pi defaults to `openai-codex/gpt-6.2-sol`. The local model listing confirmed availability after Codex sign-in. The offline model list also includes `deepseek/deepseek-flash`. Inspect actual model selection and reasoning when testing a profile.

## Profiles

Run these from any project directory after linking the configuration.

| Profile | Command | Default tools |
|---|---|---|
| Interactive | `pi` | `read`, `bash`, `edit`, `write`, `codemode`, `ask_user_question`, `schedule_prompt` |
| Orchestrator | `pi --agent-dir "$HOME/.pi/agent/profiles/orchestrator" --no-approve --no-mcp --no-skills` | `read`, `grep`, `find`, `ls`, `ask_user_question` |
| Executor | `pi --agent-dir "$HOME/.pi/agent/profiles/executor" --no-approve --no-mcp` | `read`, `bash`, `edit`, `write`, `codemode` |
| Reviewer | `pi --agent-dir "$HOME/.pi/agent/profiles/reviewer" --no-approve --no-mcp --no-skills` | `read`, `grep`, `find`, `ls` |
| Researcher | `pi --agent-dir "$HOME/.pi/agent/profiles/researcher" --no-approve --no-mcp --no-skills` | `read`, `grep`, `find`, `ls`, `web_search`, `fetch_content` |

Each named setup has native `settings.json` and `APPEND_SYSTEM.md` files. It has its own login and session directory by default. Environment-provided credentials may be visible to any profile launched from that shell. The executor prefers `deepseek/deepseek-flash`. The other profiles use available models until explicitly configured, and each can select a different model through `--model provider/id`. Use an explicit `--model deepseek/deepseek-flash` if an executor run must reject unavailable model selection. Researcher also uses `pi-web-access@0.48.0` for DuckDuckGo search and direct HTTP retrieval. The installer seeds its home `web-search.json` from the secret-free template when the file is missing. Keep credentials and any machine-specific edits in the home copy.

All four profiles started concurrently in offline RPC tests. The executor selected DeepSeek Flash and the other profiles selected DeepSeek V4 Pro in that test. Pi reported effective thinking as `high` for all four. No prompts were sent. Add `--mode rpc --no-session` for an ephemeral RPC session. The read-only tool selection controls tools offered to the model. An RPC client can still invoke protocol commands such as `bash`, and the profiles provide no OS-level filesystem isolation.

## Plugin candidates

**Subscription quota monitoring** is installed for all five profiles. It displays quota when a profile runs in terminal Pi with a supported login. Run `pi auth login openai-codex` for Interactive, or set `PI_CODING_AGENT_DIR` to the target profile directory before running that command. Select an `openai-codex` model and use `/subs-usage refresh` if needed. The separate `openai` sign-in does not have its own quota reading in this plugin. Use Paseo’s built-in Usage view for host-wide Codex quota.

The shared configuration uses native retry. The customizable footer is installed for Interactive Pi. Emotes remain deferred.

| Candidate | Interactive | Orchestrator | Executor | Reviewer | Researcher |
|---|---|---|---|---|---|
| Native retry | On | On | On | On | On |
| Subscription usage | Terminal only | Terminal only | Terminal only | Terminal only | Terminal only |
| Footer | Terminal only | Off | Off | Off | Off |
| Ask user | On | On | Off | Off | Off |
| Side questions | Terminal only | Off | Off | Off | Off |
| Web access | Off | Off | Off | Off | On |
| Scheduling | Terminal only | Off | Off | Off | Off |
| Emotes | Optional | Off | Off | Off | Off |
| Code Mode | On | Optional | On | Optional | Optional |

| Candidate and pinned version | Compatibility and tradeoffs |
|---|---|
| [`pi-subs-usage@0.1.2`](https://pi.dev/packages/pi-subs-usage) | Installed for all profiles with `@mocito/install-telemetry@0.1.1`. Install telemetry is disabled in each profile. Polls supported quota endpoints with Pi-managed credentials. DeepSeek and Paseo RPC sessions are outside its coverage. Offline extension loading passed on Pi 1.8.0. Live Codex quota appeared in the Interactive footer without sending a prompt. Other profiles require their own supported login for live quota. |
| [`pi-footer@0.5.1`](https://github.com/wobondar/pi-footer) | Installed for Interactive Pi with `chalk@6.0.1`. Uses the default layout with [Thomasmore's subscription quota widget](https://github.com/thomasmore/dotfiles/blob/master/.pi/agent/extensions/pi-footer.json) after context usage. Quota appears inline when available, and its duplicate status row entry is hidden. Use `/footer` to customize it. |
| [`@juicesharp/rpiv-ask-user-question@2.16.0`](https://github.com/juicesharp/rpiv-mono/tree/main/packages/rpiv-ask-user-question) | Installed for Interactive and Orchestrator with `@juicesharp/rpiv-config@2.16.0`. Pi supplies TypeBox and its host libraries. The optional localization package is absent. Offline tests with mocked RPC dialogs passed for selection, cancellation, and no-UI behavior. A live Paseo Orchestrator smoke test created a structured question and returned the selected answer to Pi through the daemon. The graphical dialog was not inspected. |
| [`@juicesharp/rpiv-btw@2.16.0`](https://github.com/juicesharp/rpiv-mono/tree/main/packages/rpiv-btw) | Installed for interactive Pi. Run `/btw <question>` in terminal Pi, including a Paseo terminal pane. It uses the current model and keeps side-thread history in memory, outside the main transcript. Paseo agent tabs use RPC, which cannot render its overlay. Registration was verified without inference. |
| [`pi-web-access@0.48.0`](https://github.com/nicobailon/pi-web-access) | Node ≥22.19 declared, with npm dependencies including Undici, extraction libraries, and MCP SDK. Installed for Researcher. Search sends queries to DuckDuckGo only. Page retrieval uses direct HTTP. Hosted fallback, browser cookies, media processing, and automatic model-generated page answers are disabled. |
| [`pi-schedule-prompt@0.5.1`](https://github.com/tintinweb/pi-schedule-prompt) | Enabled for terminal Pi with `croner@10.0.1` and `nanoid@5.1.16`. Use `/schedule-prompt` to inspect or manage jobs. By default jobs send a follow-up to their originating Pi session and fire only while it is open. Avoid registering the same job in Pi and Paseo. Offline tool and command checks passed without scheduling a run. |
| [`pi-emote@0.3.0`](https://github.com/cgxeiji/pi-emote) | Published npm identifier verified. Pi TUI and coding-agent peers. Cosmetic terminal widget with a UI guard. Leave disabled by default. |

The deprecated `@narumitw/pi-retry` package was removed in favor of native retry.

References: [Pi upstream](https://github.com/earendil-works/pi), [Pi documentation](https://docs.pi.dev/), and [Thomasmore's reference settings](https://github.com/thomasmore/dotfiles/blob/master/.pi/agent/settings.json).
