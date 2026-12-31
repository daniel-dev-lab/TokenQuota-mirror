# TokenQuota

A Windows **taskbar (tray) app** that tracks LLM / provider token usage and cost
across **every provider, CLI and desktop client** on your machine — in one
SQLite database, with a live dashboard, a month-end spend forecast, quota
alerts and a metering proxy.

- **Tray icon** shows your worst quota % (or 30-day cost) at a glance, coloured
  green → amber → red. Left-click opens the native TokenQuota window;
  right-click for actions. Closing the window hides it back to the tray.
- **Native all-in-one window** (no browser) — sidebar navigation (Dashboard /
  Providers / Activity / Settings; `Ctrl+1-4` switch views, `Ctrl+K` opens a
  command palette to jump to providers/models/actions, tray menu deep-links
  straight to a view), KPI cards with sparklines, period deltas and click-to-
  filter ranges, a smooth gradient usage chart (**Bars / Lines / Area**, hover
  read-out, animated transitions) with range/provider filters, provider cards
  with quota donut gauges + sparklines, top models, recent events, CSV export,
  and full settings (keys masked, accent theming, autostart, proxy).
  A **Model efficiency** panel ranks models by $/1M tokens with cache share
  and average call size; the forecast card shows budget pace (% of month vs
  % of budget) plus a likely-spend range from daily-spend variability;
  heatmap cells are hoverable with month labels and the active streak
  outlined; **Copy summary** (top-right, Ctrl+K or tray menu) puts a
  shareable one-glance report on the clipboard — the same text as
  `TokenQuota --summary`. The Dashboard also has a **Share of usage**
  segmented bar and a **Usage by weekday** panel; Providers can switch to a
  compact **table**; Activity gains a coverage line and **Export visible**
  for the filtered events; Settings has an interface-scale (zoom) control;
  `Ctrl+F` focuses search. The whole window uses a glass/gradient theme
  with glowing chart peaks and hover tooltips. Clicking a model opens a
  **model detail** dialog (token-mix bar, $/1M, copyable stats); the
  forecast card has a **what-if budget** slider with a one-click
  "Use as budget"; the chart can overlay a dashed **moving-average line**;
  headings use the real Segoe UI Bold face; the saved window size is
  clamped to fit smaller screens. Provider cards and dialogs project
  **days until quota full** at the recent pace (reset-aware), dialogs can
  copy a provider summary, and alert thresholds are editable in Settings.
  The window reopens on your **last view**; sessions show their **span**;
  Settings can **test the metering proxy**; events carry relative-age
  tooltips (`--events` prints the newest rows in the terminal). The
  cost chart draws a red **daily-budget-pace line** when a monthly budget
  is set, provider dialogs chart quota history with min/now/max, and
  `Ctrl+Alt+S` scans logs from anywhere. The Dashboard's **Biggest
  movers** panel ranks providers by change vs the previous period, the
  window can be **pinned on top** of other apps, and chart hovers show
  each provider's share.
  A **Focus mode** (topbar, palette, or
  tray menu) hides every panel except the chart; ranges now include
  **90d**; the worst-quota KPI is a donut gauge; clicking an event copies
  it to the clipboard; Activity leads with a red **budget-forecast alert**
  when projected spend exceeds the budget; Settings can **back up
  config.toml** with one click; Focus mode, the provider table, and the
  chart average line are **remembered** across restarts; line charts label
  their right-edge ends; session rows filter events by provider. Hidden,
  minimized, occluded or **Paused** windows stop refreshing and repainting;
  showing or unpausing a stale window refreshes it at once.
  A web dashboard with the same chart toggle remains available via `--dashboard`
  at `http://127.0.0.1:7432/` for headless/remote use (provider search/filter,
  per-model cache + colour-coded $/1M columns, copy-summary, auto-refresh
  toggle, KPI sparklines, quota donut gauges, forecast pace bar, accent
  themes, **light/dark theme**, gradient chart bars with hover tooltip and
  an optional moving-average line, click-a-provider chart filtering,
  provider sorting, click-a-model token-mix details, **compact density**
  toggle, per-provider “polled Xm ago”, events provider/limit filters,
  click-an-event-to-copy, per-provider cost-share bars, a client-side
  **Export JSON**, remembered range/chart/metric choices, quota-full projections, per-provider copy buttons, an alerts thresholds editor with presets, per-provider + quota-history sparklines, a budget-pace line on the cost chart, a Biggest-movers panel, chart PNG/fullscreen, and relative-age event titles; press `/` to
  search providers, `c` to copy the summary, `1`–`4` to switch range).
- **Month-end spend forecast** — projects this calendar month's spend (UTC)
  from month-to-date spend plus the average daily spend of the previous 7
  completed UTC days × days left in the month. It is shown in the native
  Dashboard and the web dashboard, and included in `--status` and
  `/api/status` as `forecast`. Set the optional `monthly_budget_usd` in
  Settings to compare the forecast with your overall monthly budget and get a
  Windows toast when actual spend reaches the budget or the forecast goes over
  it.
- **Metering proxy** at `http://127.0.0.1:8787/v1` — point *any*
  OpenAI-compatible client at it (SDKs, Claude Code, Codex, Cursor, desktop
  apps, curl…) and every response’s own `usage` block is recorded — streaming
  included. This is how providers with no usage API still get counted.
- **Local log scanners** import real usage already on disk: Claude Code, Muse,
  Gemini CLI, OpenCode (SQLite), VS Code Copilot, Cursor, Continue, Cline/Roo,
  Aider, plus any JSONL folders you add under *watch paths*.
- **Provider API polling** for hard quota/balance numbers where providers offer
  them (OpenAI org usage/costs with an Admin key, Anthropic Admin/Analytics +
  Claude subscription OAuth quota, OpenRouter key spend/credits, DeepSeek
  balance, xAI management billing, Together/Fireworks/Mistral admin usage,
  Azure Monitor metrics with an ARM token, rate-limit headers for Groq, …).
  Where no public usage API exists, TokenQuota says so and counts locally —
  it never invents numbers.

Everything is stored locally in `%APPDATA%\TokenQuota\` (`tokenquota.db`,
`config.toml`, `tokenquota.log`). Nothing leaves your machine except the
provider API calls you configure.

## Quick start

**Download:** <https://github.com/daniel-dev-lab/TokenQuota-mirror> (public
release mirror repository; files are served from
`https://raw.githubusercontent.com/daniel-dev-lab/TokenQuota-mirror/main`) —
Windows 10/11 (x64).
Direct exe: <https://raw.githubusercontent.com/daniel-dev-lab/TokenQuota-mirror/main/download/TokenQuota.exe>.
Setup bundle (exe, `install.ps1`, config example and README):
<https://raw.githubusercontent.com/daniel-dev-lab/TokenQuota-mirror/main/download/TokenQuota-Setup.zip>.

Install from PowerShell (downloads the exe, checks its SHA-256, installs to
`%LOCALAPPDATA%\TokenQuota`, creates shortcuts and turns on autostart):

```powershell
irm https://raw.githubusercontent.com/daniel-dev-lab/TokenQuota-mirror/main/download/setup.ps1 | iex
```

If the mirror host itself is unreachable, use the same command with the
fallback host:

```powershell
irm https://tokenquota.freebuff.site/download/setup.ps1 | iex
```

Fallback hosts: <https://tokenquota-va28jw.freebuff.site> and
<https://tokenquota.freebuff.site>. They serve the same release files on
Freebuff Sites. Once `setup.ps1` is running it tries the independent mirror
first, then the fallback host for the exe and installer downloads. A Freebuff
Sites request allowance block (HTTP 429) does not stop downloads or updates
because the mirror is a separate host.

1. Run `TokenQuota.exe` — it docks to the tray and opens nothing else.
   First run creates `%APPDATA%\TokenQuota\config.toml` with defaults.
2. Click the tray icon (or right-click → **Open TokenQuota**, or run
   `TokenQuota.exe --open`) to show the native window. Local logs are scanned
   automatically every minute. Use **Bars/Lines/Area** above the chart to switch
   graph type; the choice can be persisted as `default_chart` in Settings.
3. Add keys (best via environment variables, see below) and press
   **Poll providers** in the dashboard, or right-click tray → *Poll providers now*.
4. Optional: open **Settings** and set **Overall monthly budget USD** to
   compare the month-end forecast with your budget and get Windows toast alerts
   when spend or the forecast crosses it.
5. Optional: right-click tray → **Metering proxy** to enable the proxy, then
   point clients at `http://127.0.0.1:8787/v1` (examples below).
6. Optional: right-click tray → **Start with Windows** for autostart. Installed
   builds change the entry through `install.ps1 -Autostart on|off`.
7. Optional: **Settings → Updates → Check for updates** (or the tray menu)
   checks `release.json` for a new version; **Install update** downloads it,
   verifies its SHA-256 and restarts. See [Updates](#updates).

From source (Rust installed):

```powershell
cargo build --release
.\target\release\TokenQuota.exe --init   # writes default config, prints paths
.\target\release\TokenQuota.exe          # tray app
```

Or use `install.ps1` from a release folder: it stops only the TokenQuota.exe in the
target install folder (`%LOCALAPPDATA%\TokenQuota`), installs there, creates shortcuts, enables autostart,
and registers TokenQuota in Windows Settings > Apps > Installed apps. Run it
again to update; add `-Silent` for unattended runs, `-Test` to check without changes, or `-Uninstall` to remove the app:
`powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall`.

## CLI

`TokenQuota.exe` with no arguments runs the tray app. Useful commands:

| Command | What it does |
|---|---|
| `--scan [--json]` | Import new local-log events now |
| `--poll [--provider ID] [--json]` | Poll provider APIs now |
| `--status` | Totals, month-end forecast + provider snapshots as JSON |
| `--summary [--json] [--budget USD]` | One-glance report: today/7d/30d/all-time totals, month-end forecast with likely range vs budget (`--budget` previews a hypothetical budget, not saved), worst quota, top provider/model, cache-hit ratio, active-day streak |
| `--providers` | Configured providers (keys masked) |
| `--once` | Scan + poll + status JSON, then exit |
| `--doctor [--json]` | Every local token source: found?, events/tokens imported, provider key status, DB/WAL size + oldest event |
| `--vacuum` | Checkpoint + VACUUM + ANALYZE; reports counts and DB size before/after |
| `--events [--limit N] [--provider ID]` | Most recent events as a table (default 20) |
| `--alerts` | Providers currently over alert thresholds + budget-forecast status (read-only, no toasts) |
| `--top [--json]` | Top providers / models / sources (30d) as text tables or JSON |
| `--backup [FILE]` | Checkpoint and back up the SQLite database |
| `--export [file.csv] [--range 24h\|7d\|30d\|all]` | CSV export |
| `--dashboard` | Dashboard only (foreground) |
| `--proxy` | Metering proxy only (foreground) |
| `--open` | Show the running app's native window (starts it if needed) |
| `--check-update [--json]` | Check the published `release.json` for a newer version (sends no credentials) |
| `--update --yes [--restart]` | Download, verify SHA-256 and replace this exe (with `--restart`, start the new version and exit) |
| `--gui` | Native window only (foreground) |
| `--autostart on\|off\|status` | Windows autostart entry; `on`/`off` run the installed `install.ps1 -Autostart` and `status` reads the Run value |
| `--init` | (Re)write default config and print paths |

### Report commands (shared by the CLI and the dashboard API)

The same report functions back the CLI and the web dashboard API, so a number
seen in one matches the other for the same range/filter. They accept
`--range`, `--provider`, `--project`, `--limit`, and `--json` where sensible:

`--report`, `--top`, `--monthly`, `--sessions`, `--models`, `--sources`,
`--coverage`, `--percentiles`, `--anomalies`, `--savings`, `--habits`,
`--digest [--markdown|--format md]`, `--budgets`, `--projects`,
`--reconcile`, `--cost-sources`, `--onboarding`, `--budget-plan`,
`--cash-flow`, `--budget-alerts`, `--daily-summary`, `--daily-history`,
`--weekly-report [--csv]`, `--monthly-report [--month YYYY-MM] [--csv]`, `--top-days`, `--what-changed`, `--next-month`,
`--savings-scenario FROM TO`, `--quota-forecast`, `--week-compare`,
`--calendar [--month YYYY-MM]`, `--price-gap`, `--forecast`,
`--budget-runway`, `--project-compare`, `--search TEXT`, `--retention-preview`.

Also: `--export-report --group-by day|week|month|provider|model|session|source|project|cost_source`,
`--export [--limit N] [--offset N] [--order-by time|tokens|cost] [--sort asc|desc]`
(JSON with `--json`), `--check-config [--json]` (validate config without
opening the database), `--price-list [status|preview|apply|remove]
[--file FILE] [--yes]` and `--prices [--model M] [--json]` (signed price
list), `--import-invoices FILE [--source S] [--yes]`, `--list-invoices`,
`--edit-invoice ID [--cost USD] [--tokens N|none] [--yes]`,
`--delete-invoices [--yes]`, `--set-budget USD`,
`--set-project-budget NAME --usd USD|--clear`,
`--tag-session ID --project NAME|--clear`, `--verify-backup FILE`,
`--list-backups`, `--db-info`, `--diagnostics`.
Invalid `--sort`/`--order-by`/`--group-by` values exit with a did-you-mean hint.

The **Weekly report** and **Monthly report** panels in the web dashboard (each
with a Download CSV button), the **Monthly report** section in the native
Dashboard (with Copy CSV and month navigation), `--weekly-report` /
`--monthly-report` and `/api/weekly-report` / `/api/monthly-report` show one
period in a single view: spend, calls and tokens, last-period comparison at
the same elapsed time, budget limits (monthly cycle, weekly and daily), spend
anomalies and big jumps, day rows from saved daily records, and project/model
breakdowns. The monthly report covers the current local calendar month from
the first day through today, or a selected past local calendar month from the
first through the last day (`--monthly-report --month YYYY-MM`,
`/api/monthly-report?month=YYYY-MM`, or the month selector in the web and
native dashboards), with its own CSV download
(`tokenquota-monthly-report-<month>.csv`). Past-month day rows use saved
daily summary records where present without rewriting completed days; a
missing completed day is calculated from recorded usage and saved once.
## Providers & keys

Keys are resolved in this order: saved config key (Windows DPAPI-protected
`api_key_protected`, or legacy plaintext `api_key`) → the env var below →
local tool credentials, only when the provider is enabled, `local_credentials
= true` is set on it (the **Read local tool credentials** checkbox in
Settings), and no key is supplied above. Local tool credentials are the
Freebuff CLI login (Windows Credential Manager) for `freebuff`, OpenCode
`auth.json` keys for the matching provider id, and Claude Code's OAuth login
for `anthropic` subscription quota (also skipped when an Anthropic API or
Admin key is supplied). `local_credentials` defaults to `false`. When it is
off, TokenQuota only checks whether a matching usable local credential exists
for an enabled provider with no supplied key, so the web and native dashboards
can show a notice with a one-click **Turn on local credentials** button. An
expired or invalid Claude Code login is not offered. It does not use, track or
show the credential value until you turn it on. Disabled providers and
providers with a supplied key are not checked. Once opted in,
OpenCode `auth.json` and the Freebuff CLI login are read fresh on every
lookup, so a new key or login applies without a restart. Claude Code's OAuth
`expiresAt` time is checked before the token is used: an expired login is not
sent to the Anthropic API, and the `anthropic` provider reports `expired`
with the expiry time until you sign in again with `claude`. Malformed
auth.json or entries without an API key are reported as an invalid local
credential.
Settings encrypts the keys you enter with Windows Data Protection (DPAPI) for
the current Windows user, so `config.toml` holds no plaintext key. Existing
plaintext keys still load and are protected automatically at startup (or on
the next save). Prefer env vars.

| Provider id | Env var | Quota/usage source |
|---|---|---|
| `openai` | `OPENAI_API_KEY` (+ org **Admin** key `sk-admin-…` for usage API; set `org_id` if needed) | Org usage + costs APIs (30d tokens/$); legacy credit grants best-effort. Normal key → 403 on usage API, counted locally/proxy. |
| `anthropic` | `ANTHROPIC_API_KEY`, `ANTHROPIC_ADMIN_KEY` | Analytics/usage + cost reports (Admin/Analytics key); **Claude Pro/Max subscription quota** from Claude Code’s OAuth login, used only when the `anthropic` provider is enabled with `local_credentials = true` and no Anthropic API or Admin key is supplied (when off, TokenQuota only checks whether a non-expired login exists for the opt-in notice). Expired logins (`expiresAt` in the past) and malformed `expiresAt` values are ignored and reported; an OpenCode key for anthropic stays usable. |
| `openrouter` | `OPENROUTER_API_KEY` | `/key` spend + limit (real quota %), `/credits` account balance. |
| `deepseek` | `DEEPSEEK_API_KEY` | `/user/balance` remaining balance. No token-history API. |
| `google` | `GEMINI_API_KEY` or `GOOGLE_API_KEY` | Models list. No public usage API (AI Studio dashboard only) — counted via Gemini CLI logs / proxy. Optional Vertex quota *limits* with `options.project_id` + `GOOGLE_ACCESS_TOKEN`. |
| `azure` | `AZURE_OPENAI_API_KEY`, `options.endpoint=https://RESOURCE.openai.azure.com` | Deployments list. Token metrics (30d) with `options.subscription_id/resource_group/account_name` + Entra ARM token in `arm_token_env` (default `AZURE_ARM_TOKEN`). |
| `groq` | `GROQ_API_KEY` | Models + live `x-ratelimit-*` headers. No public usage API — counted locally/proxy. |
| `mistral` | `MISTRAL_API_KEY`, `MISTRAL_ADMIN_KEY` (Enterprise) | Admin usage + spend-limit when admin key present. |
| `together` | `TOGETHER_API_KEY` (org-scoped) | Org billing usage (current month $). |
| `fireworks` | `FIREWORKS_API_KEY`, `options.account_id` / `FIREWORKS_ACCOUNT_ID` | billingUsage tokens + rated cost summary. |
| `xai` | `XAI_API_KEY`; management: `XAI_MANAGEMENT_API_KEY` + `options.team_id`/`XAI_TEAM_ID` | Management usage $, prepaid balance, spending limits. |
| `cohere` | `COHERE_API_KEY` | Models. No usage API — counted locally/proxy. |
| `perplexity` | `PERPLEXITY_API_KEY` | Models. No Sonar usage API — per-response `usage.cost` captured via proxy. |
| `github` | `GITHUB_TOKEN` | Catalog only (GitHub Models retired 2026-07-30); local Copilot logs still counted. |
| `ollama` | — (`options`/base_url, default `http://127.0.0.1:11434`) | Local models + loaded models. No usage API — point Ollama clients at the proxy to count. |
| `lmstudio` | — (default `http://127.0.0.1:1234/v1`) | Local models. Same proxy note as Ollama. |
| `llamacpp` | — (default `http://127.0.0.1:8080/v1`) | llama.cpp server models + busy slots. Count tokens via proxy (upstream `llamacpp`). |
| `bedrock` | `AWS_ACCESS_KEY_ID`/`AWS_SECRET_ACCESS_KEY`, `options.region` | CloudWatch `AWS/Bedrock` Input/OutputTokenCount (30d, SigV4-signed) + foundation-model catalogue. |
| `freebuff` | `FREEBUFF_TOKEN` (or the Freebuff CLI login in Credential Manager, used only when the `freebuff` provider is enabled with `local_credentials = true` and no token is supplied in config or env; when off, TokenQuota only checks whether the entry exists for the opt-in notice) | Live session quota (daily freebucks, session windows, wallet) + usage-summary daily history import; local FreeTokens receipts counted per run. |
| `cerebras`, `sambanova`, `deepinfra`, `novita`, `moonshot`, `zhipu`, `dashscope`, `minimax`, `huggingface` | `CEREBRAS_API_KEY`, `SAMBANOVA_API_KEY`, `DEEPINFRA_TOKEN`, `NOVITA_API_KEY`, `MOONSHOT_API_KEY`, `ZHIPU_API_KEY`, `DASHSCOPE_API_KEY`, `MINIMAX_API_KEY`, `HF_TOKEN` | OpenAI-compatible endpoints (models probe via generic poller). Usage counted via proxy/local logs; add `limit_usd` for a computed quota %. |
| ChatGPT/Codex subscription | Muse login (`~/.codex/auth.json`) | Primary-window quota % read best-effort from the Codex backend when logged in (shown under `openai`). |
| any other id with `kind="generic"` | your choice | OpenAI-compatible `base_url`: probes `/models` (and `/v1/models`); optional `options.usage_path` parsed for token totals. |

Set a hard budget per provider in config (`limit_usd` or `limit_tokens`) and
TokenQuota computes a quota % from counted usage even when the provider has no
quota API. Alert thresholds (default 50/75/90/95%) fire Windows toast
notifications: a `limit_usd` budget alert shows 30-day spend against that
budget, and other quota alerts show the quota value. If a toast cannot be
shown, TokenQuota falls back to a tray balloon.

The optional overall `general.monthly_budget_usd` compares total spend from
all providers with one monthly budget. It fires a Windows toast when actual
spend for the month reaches the budget, or when the month-end forecast goes
above it. Forecast alerts re-arm if the forecast drops back under the budget;
both alerts fire at most once per crossing per calendar month.

Background alerts also catch runaway usage before a budget limit. During
background scans, manual scans/polls, settings saves and dashboard refreshes,
and every few seconds in headless proxy and native-only GUI modes, TokenQuota
checks yesterday and today (up to the current time) for spend
anomalies (day total, named project and named model, using the existing
anomaly rules) and big jumps (day over day, at least $5.00 and 50%) on the
configured spend basis. Each new finding sends a Windows toast (tray balloon
fallback) and the optional `general.alert_webhook_url` JSON POST with `kind`
`spend_anomaly` or `big_jump` and the existing alert message as the body;
same-kind findings from one check are grouped into one toast and webhook. Each
anomaly or jump alerts once; repeats are suppressed for a one-hour cooldown and
after that only alert again when severity rises (elevated to spike) or spend
grows by at least $1.00 and 10%. Alert state is kept in the
`spend_anomaly_alerts` DB meta row for 7 days and shown by `--status`,
`/api/status`, `--budget-alerts` and `/api/budget-alerts`. The first recorded
day is never treated as a big jump.

## Local sources counted automatically

| Source | Where | Notes |
|---|---|---|
| Claude Code | `%USERPROFILE%\.claude\projects\**\*.jsonl` | Per-message `message.usage`, deduped by `message.id` (cache read/creation included). |
| Muse | `%USERPROFILE%\.codex\sessions\**\rollout-*.jsonl` (+ archived) | New `token_usage_record`s and older `token_count` deltas; cached ⊆ input handled. |
| Gemini CLI | `%USERPROFILE%\.gemini\tmp\*\chats\session-*` | JSONL and legacy JSON; thoughts billed as output-rate reasoning. |
| OpenCode | `%USERPROFILE%\.local\share\opencode\opencode.db` (v1 `message` + v2 `session_message`) and legacy `storage\message\*.json` | Per-message tokens + cost as recorded by OpenCode; cursor-incremental. |
| VS Code Copilot | `%APPDATA%\Code\User\workspaceStorage\*\chatSessions\*.jsonl` | Operation-log replay; per-request prompt/output/cached tokens. |
| Cursor | `%APPDATA%\Cursor\User\globalStorage\state.vscdb` | Best-effort: last-bubble `tokenCount` (a floor, not a sum). |
| Continue | `%USERPROFILE%\.continue\sessions\*.json` | Per-message `usage` where present. |
| Cline / Roo Code | VS Code `globalStorage\…\tasks\<id>\ui_messages.json` | Embedded `tokensIn/tokensOut/cacheReads/cacheWrites/cost` payloads. |
| Aider | `**\.aider.chat.history.md` (bounded walk of your home/projects) | Parses `Tokens: X sent, Y received. Cost: $…` status lines. |
| **Freebuff** | `%LOCALAPPDATA%\FreeTokens\freebuff-hosted-usage.json` (FreeTokens receipts) + `~/.config/manicode/projects/*/chats/*` + live account API | Per-run receipts `receipt.metrics.usage` (upserted as runs evolve); CLI `chat-messages.json` on newer builds; and the Freebuff **usage-summary** API (lifetime, 7-day, daily history, streak, session units) plus the **session** API (today's freebucks meter — the "Highest quota used" signal — day/week/month session windows and wallet balance), using `FREEBUFF_TOKEN`, a configured key, or the CLI login token from Windows Credential Manager (`freebuff-cli/…`, used only when the `freebuff` provider is enabled with `local_credentials = true` and no token is supplied in config or env; when off, only the entry's presence is checked for the opt-in notice). Missing days from the account history are imported once; exact receipts always win over daily aggregates; `--doctor` counts the account-API aggregates (`api:freebuff`) alongside receipts. |
| **Jan** | `%APPDATA%\Jan\data\threads\<id>\messages.jsonl` | Assistant `metadata.usage{inputTokens,outputTokens}`; provider/model from `thread.json`. |
| **Junie** (JetBrains agent/CLI) | `~/.junie/sessions/*/events.jsonl` | `LlmResponseMetadataEvent` modelUsage per call. |
| **Cherry Studio** | `%APPDATA%\CherryStudio\Data\cherrystudio.sqlite` + agent logs | `ai_usage_record` ledger (schema-probed) + agent-mode Claude JSONL. |
| **Auggie CLI** | `~/.augment/sessions/*.json` | Completed turns, last response-node token_usage. |
| **LM Studio** | `~/.lmstudio/server-logs/**/*.json` | Per-request server response `usage`. |
| **Kilo Code** | VS Code `globalStorage\kilocode.kilo-code\tasks` + `~/.local/share/kilo/kilo.db` | Extension ui_messages payloads (started+deleted; cache-inclusive heuristic) and CLI SQLite message tokens. |
| **Crush** | per-project `.crush\crush.db` (found via `%LOCALAPPDATA%\crush\projects.json` + bounded walk) | Session counters are latest-request only — TokenQuota records counter *increases* (floor estimate; cumulative cost delta is exact). |
| **Amp** (legacy) | `~/.local/share/amp/threads/*.json` | Per-message usage (usageLedger fallback). Current Amp is server-authoritative. |
| **Qwen Code** | `~/.qwen/projects/*/chats/*.jsonl` (+ `tmp/`, archive deduped by uuid) | `usageMetadata` Gemini dialect. |
| **Goose** | `%APPDATA%\Block\goose\data\sessions\sessions.db` | `usage_ledger` per-call rows. |
| **Zed** | `%LOCALAPPDATA%\\Zed\\threads\\threads.db` | zstd thread blobs: request + cumulative token usage, incl. subagent threads. |
| *Your watch paths* | Settings → watch paths | Any JSONL logs: usage objects are found recursively (OpenAI/Anthropic/Gemini/Codex/camelCase dialects). |

Run `TokenQuota.exe --doctor` (or see **Local token sources** in the GUI) to see
every store above: whether it was found on this machine and how many
events/tokens have actually been imported from it.

Known local limits (reported honestly by `--doctor`): Kiro stores **credits,
not tokens**; Windsurf caches are encrypted protobuf; Trae’s DB is
SQLCipher-encrypted; Chatbox uses LevelDB/IndexedDB (not parsed); Zed’s `threads.db` zstd blobs
are parsed (request + cumulative usage, incl. subagent threads); JetBrains IDE chat XML carries no token
fields (Junie sessions above cover the JetBrains agent). |

Token accounting is normalised everywhere: `input` = uncached input billed at
the full rate, cache read/creation separate, `reasoning` is a subset of output
(never double-counted), `total = input + output + cache_read + cache_creation`.
Costs use provider-reported cost when available, otherwise TokenQuota’s price
table ($/1M tokens for major models; override per model under `[pricing]`).

## Metering proxy

Enable it (tray menu, dashboard Settings, or `--proxy`), then point clients at:

```
http://127.0.0.1:8787/v1
```

The proxy forwards to the configured `proxy_upstream` provider (default
`openai`), injecting that provider’s key only if the client sent none, and
records usage from the response (including streamed responses, where the
final usage chunk is used). Per-request override header:
`x-tokenquota-upstream: <provider-id>` (e.g. `anthropic`, `deepseek`, `ollama`).

Examples:

```powershell
# OpenAI SDK / curl against the proxy (key injected from TokenQuota config):
curl http://127.0.0.1:8787/v1/chat/completions -H "content-type: application/json" `
  -d '{"model":"gpt-5","messages":[{"role":"user","content":"hi"}]}'

# Claude Code (Anthropic upstream):
$env:ANTHROPIC_BASE_URL = "http://127.0.0.1:8787"
# plus header support is automatic when ANTHROPIC_API_KEY is set by Claude Code itself.
```

Anything that speaks OpenAI-compatible HTTP works: OpenAI/Anthropic SDKs with a
custom `base_url`, Continue/Cline with a custom base URL, LM Studio/Ollama
clients (upstream `ollama`/`lmstudio`), scripts, and desktop apps with an
“custom endpoint” setting.

## Configuration

`%APPDATA%\TokenQuota\config.toml` — see `config.example.toml` in this repo for
a fully-commented template. Sections: `[general]` (ports, intervals, proxy,
alert thresholds, optional `monthly_budget_usd`, `default_chart` =
bar|line|area, `update_check`, `update_url`), `[[providers]]` (id/kind/key/env/base_url/limits/options),
`[pricing."model-prefix"]` (`input`/`output`/`cache_read`/`cache_creation`
per 1M tokens) and `watch_paths`.

Env overrides: `TOKENQUOTA_HOME` (data dir), `TOKENQUOTA_CONFIG` (config file).

## Updates

TokenQuota checks the published release feed on the independent mirror
(`https://raw.githubusercontent.com/daniel-dev-lab/TokenQuota-mirror/main/release.json`) for a newer version.
If the mirror fails or returns HTTP 429, it tries the Freebuff Sites feeds
`https://tokenquota-va28jw.freebuff.site/release.json` and
`https://tokenquota.freebuff.site/release.json` automatically. Exe downloads
try the same mirror-first host list. Existing configs that still hold an old
Freebuff default feed URL migrate to the mirror-first list. Set
`general.update_url` to override the feed with one custom URL.

- **Automatic check**: shortly after start and every 6 hours while
  `general.update_check = true` (the default). Turn it off in config or with
  the **Check for updates automatically** checkbox in Settings.
- **One-click update**: when a newer version exists, a banner and
  **Settings → Updates** show **Install update vX.Y.Z**. TokenQuota downloads
  the new exe, checks its SHA-256 against `release.json` (in memory and again
  on the staged file), and only then swaps it in and restarts. If the exe
  folder is read-only (for example Program Files), the replace fails safely
  and the current exe stays in place. An older installed `install.ps1` is
  replaced from the copy bundled in the exe when Start with Windows or
  uninstall next uses it.
- **Tray menu**: right-click the tray icon → **Check for updates**, or
  **Install update vX.Y.Z** when an update is known.
- **CLI**: `TokenQuota.exe --check-update [--json]` checks only.
  `TokenQuota.exe --update --yes` downloads, verifies and replaces the exe
  (quit the tray app first, then start it again). Add `--restart` to start the
  new version automatically.
- **No credentials**: update traffic is plain GET requests to the release
  mirror and fallback hosts only. No API keys, tokens, cookies, `Authorization`
  headers or machine IDs are sent. The exe URL and any redirect must use HTTPS
  and stay on the feed site or a declared mirror/fallback host; plain HTTP is
  accepted only for loopback addresses (local testing). `general.update_url`
  overrides the feed URL.

## Privacy & safety

- Dashboard and proxy bind to **127.0.0.1 only**. Mutating dashboard requests
  must come from localhost. Don’t expose either port beyond this machine.
- API keys saved from Settings are encrypted with Windows Data Protection
  (DPAPI, current Windows user) and stored as `api_key_protected` /
  `admin_key_protected` in `%APPDATA%\TokenQuota\config.toml`. Plaintext
  `api_key` / `admin_key` entries in older configs still load and are protected
  automatically at startup (or on the next save). Env vars are unchanged. The
  dashboard only ever shows the last 4 characters. Scanners read token fields
  and model names only — never conversation content into TokenQuota’s
  database.
- OpenCode, Claude and Freebuff credentials are used only when the matching
  provider is enabled with `local_credentials = true` and no token is supplied
  in config or the environment (OpenCode `auth.json` keys, Claude Code OAuth
  token for `anthropic` subscription quota, Freebuff CLI token from Windows
  Credential Manager for the usage-summary API). `local_credentials` is off by
  default. When it is off, TokenQuota checks only whether a matching usable
  credential exists (OpenCode key entry, non-expired Claude OAuth token,
  Freebuff Credential Manager entry) for an enabled provider with no supplied
  key, so the web and native dashboards can show a notice with a one-click
  **Turn on local credentials** button; expired or invalid Claude Code logins
  are not offered. The value is not used, tracked for changes or shown until
  you opt in. Disabled providers and providers with a supplied key are not
  checked. The Codex/Muse login (`~/.codex/auth.json`) is read for the
  `openai` provider's Codex quota. None of these credentials are logged or
  displayed. `TokenQuota --doctor`, `/api/doctor`, `/api/config` and the Local
  tool credentials panel report each provider's local credential state, source,
  expiry and change time since TokenQuota started (never the secret); a changed
  credential is noted once in the next provider poll detail, and an expired or
  invalid Claude Code login is reported until it is fixed.

## Building

Requires a stable Rust toolchain (Windows) and Node.js. `cargo build --release`
produces `target\release\TokenQuota.exe`. `cargo test` runs the unit tests.
Debug builds use a console; release builds are tray-only (CLI flags attach to
the parent console when run from a terminal).

On Windows, `build.rs` and `build-setup.mjs` embed PE version info, an `asInvoker`
manifest and the TokenQuota icon from `resources\` in both `TokenQuota.exe` and
`TokenQuota-Setup.exe`. Other hosts skip the PE resources when they cross-build
the setup exe. `node verify-build.mjs` checks the embedded version info, manifest
and icon in the built exes, the setup ZIP contents, the input files embedded in
the setup exe, and that no unverified `.pdb` files are in the release folders.
`build-setup.mjs` compiles in `target\setup-build` and copies only the exe to
`dist\`, so the installer PDB stays out of the release files. `tools\make-icon.mjs` rebuilds
`resources\tokenquota.ico` from the site mark.

To make a release, run one command from the repo root:

```powershell
node release.mjs
```

It runs the release preflight, the tests, bumps the patch version from
`Cargo.toml` (the one version source), builds `dist\TokenQuota.exe`, smoke-tests
that exe with a temporary `TOKENQUOTA_HOME`, builds `dist\TokenQuota-Setup.exe`,
and rebuilds `site\public` (page, zip, installers, checksums and `release.json`).
It then publishes `site\public` byte-exact to the independent release mirror
configured by `production.mirrorPublish` in `site\site.json` (a git remote and
branch). The publish writes `.gitattributes` with `* -text` so Git does not
change line endings, and removes mirror files that are not part of the new
build. If a step fails before the pending release is saved, it restores
`Cargo.toml`, `Cargo.lock`, `install.ps1`, `dist\` and `site\public\`. This
restore does not revert a mirror publish that already succeeded; restore the
previous mirror files there when needed. After the mirror publish, it saves the
pending release and rollback bundle under
`releases\pending\` at the `mirror` stage, prints the mirror check step, and
exits with code 2. No preview deploy is requested yet.

Next, verify the published mirror:

```powershell
node release.mjs --resume
```

`--resume` downloads the live mirror files and compares the live `release.json`
version, file sizes and SHA-256 with the build. On `raw.githubusercontent.com`,
the page is also compared byte-for-byte; other mirror hosts check page release
markers. When the mirror passes, it prints the Freebuff Sites deploy request
for preview and exits with code 2. A script cannot call Freebuff Sites; in a
Freebuff chat, the agent runs the two deploys. After the preview deploy,
`--resume` again checks the live
preview files and the page markers; on success it prints the production deploy
request. After the production deploy, `--resume` verifies the mirror first,
then production, and records the release as the last good release. The last
good release changes only after production passes. A failed check keeps the
release pending, saves the failed check in `releases\pending\state.json`, and
leaves the last good release unchanged.

`node release.mjs --status` shows the pending release, stage, mirror URL,
commit and last mirror check, request IDs, the last live check and the next step
(`--status --json` prints the same data as JSON). After a failed mirror check,
fix the mirror and run `--resume` again. A missing, stale or HTTP 429 mirror
stops the mirror stage before preview, and stops production verification if it
fails there. After a failed preview, fix the cause, retry the deploy with the
same `requestId` (Sites allows retries with the same ID), then run `--resume`
again. If Sites answers HTTP 429 (request allowance exhausted), do not deploy
again: wait for the reset date shown in Sites, then run `--resume`.

`node release.mjs --verify-live [--environment preview|production]` runs the
post-deploy version and file hash check against the built `site\public`, or the
pending release state when a release is pending, without changing release
state. Production checks verify the independent mirror
(`production.mirrorUrl` in `site\site.json`) first, then the primary Freebuff
host. If Freebuff returns HTTP 429 (allowance block) or is unavailable, the
verified mirror still lets production pass; a missing, stale or HTTP 429 mirror
always fails. Preview checks verify only the preview URL. The generated
`release.json` and `setup.ps1` use the mirror first and the fallback host
(`production.fallbackUrl`) for automatic download fallback. GitHub's
`raw.githubusercontent.com` branch URLs can serve a cached copy for up to five
minutes after a push; wait for that cache to refresh before live verification,
or pass a larger `--wait` value.

Options: `--bump patch|minor|major` (default `patch`), `--version X.Y.Z`,
`--keep-version`, `--cancel`, `--base-url URL`, and `--wait SECONDS` (live check
retry time, default 60, with `--resume` or `--verify-live`). `--cancel` does not
roll back a mirror publish; if the mirror already serves the new version,
restore the last good files there.

Rollback notes are in `releases\release-history.json`. `releases\last-good` holds
the last good release and `releases\previous` the one before it; each bundle has
`freebuff-site.json`, the Worker and `public\`. While a release is pending or
failed, deploy `releases/last-good/freebuff-site.json` to preview and production
to return to the last good release. After a completed release, deploy
`releases/previous/freebuff-site.json` to roll back one release. These bundles
cover the Freebuff Sites hosts only; restore the mirror branch separately if the
mirror already serves the failed or canceled version.

## Uninstall

Open **Settings > Apps > Installed apps**, find **TokenQuota** and choose
**Uninstall**. Or run
`powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall` (the
installed copy is `%LOCALAPPDATA%\TokenQuota\install.ps1`). This stops the
installed TokenQuota.exe (other copies stay open) and removes the app, shortcuts, autostart entry and the
Apps & features entry. To remove usage data too, delete `%APPDATA%\TokenQuota`.
If you use TokenQuota.exe without `install.ps1`, delete the exe and shortcut,
then delete `%APPDATA%\TokenQuota`. To remove a Start with Windows entry, run
`install.ps1 -Autostart off` or delete the `TokenQuota` value under
`HKCU\Software\Microsoft\Windows\CurrentVersion\Run`. If TokenQuota is not
listed (an install from an older script), run the new `install.ps1` once to
register it.