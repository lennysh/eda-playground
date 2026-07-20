# EDA event source plugins

Event source plugins produce the event stream that `ansible-rulebook` evaluates.

## Custom (this playground)

| Plugin | Used by | Description |
|--------|---------|-------------|
| [`proxmox_monitor.py`](proxmox_monitor.py) | [`proxmox_rulebook.yml`](../../rulebooks/proxmox_rulebook.yml) | Polls Proxmox API; emits events when a VM/LXC goes `running` → `stopped` unexpectedly |

Args (typical): `host`, `node`, `user`, `token_id`, `token_secret`, `verify_ssl`, `delay`.

See [proxmox_rulebook.md](../../rulebooks/proxmox_rulebook.md).

## Other plugins in this directory

Lab/reference copies (many overlap with `ansible.eda` / `eda.builtin`):

| Plugin | Role |
|--------|------|
| `webhook.py` | HTTP POST JSON → `event.payload` |
| `alertmanager.py` | Prometheus Alertmanager webhooks |
| `kafka.py` | Kafka consumer |
| `journald.py` | systemd journal |
| `aws_cloudtrail.py` / `aws_sqs_queue.py` | AWS |
| `azure_service_bus.py` | Azure Service Bus |
| `file.py` / `file_watch.py` | File / directory watch |
| `url_check.py` | Periodic URL checks |
| `range.py` / `tick.py` / `generic.py` | Testing / synthetic events |

For production activations, prefer the published [ansible.eda](https://galaxy.ansible.com/ui/repo/published/ansible/eda/) collection sources unless you need a custom plugin such as `proxmox_monitor`.

## Loading local plugins

```bash
export ANSIBLE_LIBRARY="/path/to/eda-playground/extensions/eda/plugins/event_source${ANSIBLE_LIBRARY:+:$ANSIBLE_LIBRARY}"
```

Rulebooks reference a local plugin by short name (e.g. `proxmox_monitor:`) when that directory is on the library path.
