# tmux-layout-vault

Versioned tmux layouts. Each layout is a small YAML file under `layouts/`, and `bin/tmux-up` turns it into a running session. Layouts are reviewed like code, so a session shape is reproducible across machines.

## Quick start

```sh
./bin/tmux-up --layout work --session main
```

List what is available, then check a definition without touching tmux:

```sh
./bin/tmux-up --list
./bin/tmux-up --check work
```

## Options

| Flag | Argument | Default | Purpose |
| --- | --- | --- | --- |
| `--layout` | name | none | Layout to start; required unless `--list` is used |
| `--session` | name | `main` | Target tmux session name |
| `--config` | directory | `layouts/` | Alternate layout directory |
| `--list` | none | off | Print available layout names |
| `--check` | name | none | Validate fields and window count |
| `--dry-run` | none | off | Print tmux commands instead of running them |
| `--help` | none | off | Print usage text |

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Session started, listing printed, or layout valid |
| `1` | Layout failed validation |
| `2` | Bad usage, unknown flag, or missing layout directory |

## Layout format

```yaml
name: work
root: /srv/app
windows:
  - name: editor
    command: nvim
  - name: shell
    command: bash
```

`name` and `root` are required. Every window needs `name` and `command`. The first window becomes the session's initial window; the rest are opened with `new-window`.

## Sample dry run

Input:

```sh
./bin/tmux-up --layout monitor --session watch --dry-run
```

Output:

```
tmux new-session -d -s watch -c /var/log
tmux new-window -t watch -n tail -c /var/log tail -f /var/log/syslog
tmux new-window -t watch -n top -c /var/log top
```

## Tests

The suite is plain bash and does not require a tmux server:

```sh
./tests/run-tests.sh
```

It checks layout discovery, validation failures, and the command output produced by `--dry-run`.

## Notes

- The YAML reader supports only the flat schema shown above; nested maps are ignored.
- Paths in `root` must already exist on the host.
- Clone from `https://github.com/mqsazonova/tmux-layout-vault` if you want to track changes.
