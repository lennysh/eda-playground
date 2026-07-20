# EDA event filter plugins

Event filters run on events after a source receives them (trim fields, normalize keys, inject hosts, etc.).

## Plugins in this directory

| Plugin | Purpose |
|--------|---------|
| [`dashes_to_underscores.py`](dashes_to_underscores.py) | Rewrite dict keys `foo-bar` → `foo_bar` |
| [`json_filter.py`](json_filter.py) | Include/exclude keys (incl. glob patterns) |
| [`normalize_keys.py`](normalize_keys.py) | Normalize event key names |
| [`insert_hosts_to_meta.py`](insert_hosts_to_meta.py) | Copy host lists into `meta` for play limits |
| [`noop.py`](noop.py) | Pass-through (testing) |

## Usage in a rulebook

```yaml
sources:
  - ansible.eda.webhook:
      host: 0.0.0.0
      port: 5001
    filters:
      - dashes_to_underscores:
      - json_filter:
          include_keys: ["payload"]
          exclude_keys: ["*_url"]
```

Prefer filters from [ansible.eda](https://galaxy.ansible.com/ui/repo/published/ansible/eda/) in production when available; keep local copies for labs or when a DE does not ship them.

## Loading local filters

```bash
export ANSIBLE_FILTER_PLUGINS="/path/to/eda-playground/extensions/eda/plugins/event_filter${ANSIBLE_FILTER_PLUGINS:+:$ANSIBLE_FILTER_PLUGINS}"
```
