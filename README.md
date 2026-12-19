# noteking-wtfutil-module

[![Go Version](https://img.shields.io/badge/Go-1.22-00ADD8?logo=go&logoColor=white)](https://go.dev/)
[![wtfutil](https://img.shields.io/badge/wtfutil-custom%20module-blue)](https://github.com/wtfutil/wtf)

A custom [wtfutil](https://github.com/wtfutil/wtf) terminal dashboard widget that fetches and renders Markdown notes or a projects-and-counts overview (including `Standalone`) from a [NoteKing](https://github.com/octopus-harness/noteking) instance directly in your terminal.

Built with a **decoupled, standalone-testable architecture**: the HTTP client, configuration resolution, Markdown-to-`tview` renderer, and projects formatter compile and run unit tests independently of `wtfutil`, while the `//go:build wtfutil` integration layer plugs cleanly into `wtfutil`'s widget lifecycle.

---

## Terminal Preview

```text
┌─ Sprint Checklist ───────────────────────────────────────┐
│ # Release v1.4                                           │
│                                                          │
│ [x] Finalize API contract                                │
│ [ ] Run `go test ./...`                                  │
│ [ ] **Deploy** to staging                                │
│                                                          │
│ • Review open PRs                                        │
│ • Update changelog                                       │
└──────────────────────────────────────────────────────────┘
```

### Projects Mode (`mode: "projects"`)

```text
┌─ Noteking Projects ──────┐
│ Standalone  (0)          │
│ AI          (1)          │
│ Notes       (1)          │
│ Research    (5)          │
└──────────────────────────┘
```

---

## Architecture & Engineering Highlights

### 1. Decoupled Build-Tag Isolation (`//go:build wtfutil`)
`wtfutil` widgets normally require the full `wtfutil` dependency tree to compile or test. This module isolates `wtfutil`-coupled files (`settings.go`, `widget.go`) behind a `//go:build wtfutil` build tag, keeping the core logic (`client.go`, `markdown.go`, `settings_helper.go`) 100% dependency-free and testable with standard `go test ./...`.

### 2. Custom Markdown-to-`tview` Renderer (`markdown.go`)
- **Injection-safe tag escaping:** Escapes `[` to `[[]` before applying formatting so literal brackets in notes never break `tview` style tags.
- **Zero-regex-overhead fast paths:** Checks for `` ` `` and `**` before invoking compiled regular expressions (`inlineCodeRe`, `boldRe`).
- **Rich terminal formatting:** Supports fenced code blocks, headings, checkboxes (`[ ]` / `[x]`), bullet lists, inline code, and bold text.

### 3. Defensive HTTP Client (`client.go`)
- **Bounded timeouts & error bodies:** Enforces a 10-second `http.Client` timeout and caps error response reads via `io.LimitReader(resp.Body, 512)`.
- **Input validation:** Validates `remoteURL` and `noteID` before issuing network requests.

### 4. Flexible Configuration (`settings.go`, `settings_helper.go`)
- Supports `remoteUrl` in `wtfutil`'s `config.yml` with automatic fallback to the `NOTEKING_REMOTE_URL` environment variable.

---

## Project Structure

```text
.
├── go.mod
├── modules/
│   └── noteking/
│       ├── client.go           # HTTP client for notes, stats & projects APIs
│       ├── client_test.go      # Unit tests for API client & error handling
│       ├── markdown.go         # Markdown-to-tview formatter
│       ├── markdown_test.go    # Unit tests for formatting & bracket escaping
│       ├── projects.go         # Projects & Standalone count list formatter
│       ├── projects_test.go    # Unit tests for projects sorting & alignment
│       ├── settings.go         # wtfutil YAML config binding (//go:build wtfutil)
│       ├── settings_helper.go  # Environment/YAML URL resolution
│       ├── settings_test.go    # Unit tests for config resolution
│       └── widget.go           # wtfutil TextWidget integration (//go:build wtfutil)
└── scripts/
    └── install-into-wtfutil.sh # Syncs module, strips build tags, tests & installs wtf
```

---

## Configuration

Add the module to your `~/.config/wtf/config.yml`:

```yaml
wtf:
  mods:
    noteking:
      enabled: true
      noteId: 1
      # Optional: "note" (default) or "projects"
      mode: "note"
      # Optional: overrides NOTEKING_REMOTE_URL
      remoteUrl: "http://localhost:8080"
      refreshInterval: 300
      position:
        top: 0
        left: 0
        height: 2
        width: 2
```

To display a list of projects (including `Standalone`) and their note counts, set `mode: "projects"` (no `noteId` required):

```yaml
wtf:
  mods:
    noteking_projects:
      type: noteking
      enabled: true
      title: "Projects"
      mode: "projects"
      remoteUrl: "http://localhost:8080"
      refreshInterval: 300
      position:
        top: 0
        left: 0
        height: 2
        width: 1
```

---

## Installation & Testing

### Run Standalone Unit Tests
```bash
go test ./...
```

### Install into `wtfutil`
The included helper script syncs `modules/noteking` into your local `wtfutil` checkout, strips the standalone `//go:build wtfutil` tags, runs `wtfutil`'s module tests, and installs the `wtf` binary:

```bash
./scripts/install-into-wtfutil.sh /path/to/wtfutil
```

> **Note:** Ensure `noteking` is registered in `wtfutil/app/widget_maker.go` before running the install script.
