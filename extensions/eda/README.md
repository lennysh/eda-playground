# extensions/eda

Event-Driven Ansible content for this playground: rulebooks, plugins, and scripts.

## Rulebooks

YAML under [`rulebooks/`](rulebooks/). Demo write-ups:

| Guide | Rulebook |
|-------|----------|
| [opentrashmail_support_assist.md](rulebooks/opentrashmail_support_assist.md) | Email (OpenTrashmail) → Support Assist job templates |
| [proxmox_rulebook.md](rulebooks/proxmox_rulebook.md) | Proxmox unexpected stop → start JT |

Example vars: [`rulebooks/vars/`](rulebooks/vars/).

Full index: [root README](../../README.md#rulebooks-index).

## Event sources

Plugins in [`plugins/event_source/`](plugins/event_source/). See that directory’s [README](plugins/event_source/README.md).

**Custom (this repo):**

- `proxmox_monitor` — poll Proxmox for VM/LXC transitions from `running` → `stopped` (unexpected)

**Also vendored / common examples** (webhook, kafka, journald, alertmanager, range, tick, file, …) — prefer `ansible.eda.*` from the [ansible.eda](https://galaxy.ansible.com/ui/repo/published/ansible/eda/) collection in production; local copies are useful for labs and inspection.

## Event filters

Plugins in [`plugins/event_filter/`](plugins/event_filter/). See [README](plugins/event_filter/README.md).

## Scripts

| Script | Purpose |
|--------|---------|
| [configure_opentrashmail_webhooks.sh](scripts/configure_opentrashmail_webhooks.sh) | Point OpenTrashmail per-address webhooks at an EDA URL |
| [ignore_test_stop_lxc.sh](scripts/ignore_test_stop_lxc.sh) | Helper for Proxmox LXC stop testing |

## Running locally

```bash
# From repo root — simple webhook listener
ansible-rulebook \
  --rulebook extensions/eda/rulebooks/webhook.yml \
  -i localhost, \
  --verbose
```

For rulebooks that use **local** sources (e.g. `proxmox_monitor`):

```bash
export ANSIBLE_LIBRARY="${PWD}/extensions/eda/plugins/event_source${ANSIBLE_LIBRARY:+:$ANSIBLE_LIBRARY}"
# optional filters:
export ANSIBLE_FILTER_PLUGINS="${PWD}/extensions/eda/plugins/event_filter${ANSIBLE_FILTER_PLUGINS:+:$ANSIBLE_FILTER_PLUGINS}"
```

Or install/copy plugins into a decision environment image used by AAP EDA activations.

## AAP EDA activations

1. Sync this project (or bake plugins into a DE).
2. Create a rulebook activation pointing at the desired YAML under `extensions/eda/rulebooks/`.
3. Pass extra vars (see `rulebooks/vars/*.example.yml` where present).
4. For `run_job_template` actions, ensure Controller connectivity and that JT names/org/inventory match your lab (e.g. ansible-playground CaC).

## Related

- Root overview: [../../README.md](../../README.md)
- Support Assist playbooks/JTs: [ansible-playground demo-support-assist](https://github.com/lennysh/ansible-playground/tree/main/demo-support-assist)
