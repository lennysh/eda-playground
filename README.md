# EDA Playground

Lab and demo content for [Event-Driven Ansible](https://docs.redhat.com/en/documentation/red_hat_ansible_automation_platform/latest/html/event-driven_ansible_controller_user_guide/index) (`ansible-rulebook` / AAP EDA): rulebooks, event source plugins, filters, and helper scripts.

Companion to [ansible-playground](https://github.com/lennysh/ansible-playground) (playbooks / AAP job templates that some rulebooks call via `run_job_template`).

## Layout

```text
extensions/eda/
├── rulebooks/          # ansible-rulebook YAML (+ demo guides)
│   └── vars/           # Example activation / --vars files
├── plugins/
│   ├── event_source/   # Event source plugins (incl. custom)
│   └── event_filter/   # Event filter plugins
└── scripts/            # Demo helpers (webhooks, Proxmox test ignore, …)
```

See **[extensions/eda/README.md](extensions/eda/README.md)** for plugin inventories and how to run rulebooks locally or as AAP activations.

## Highlighted demos

| Demo | Doc | What it shows |
|------|-----|----------------|
| OpenTrashmail → Support Assist | [opentrashmail_support_assist.md](extensions/eda/rulebooks/opentrashmail_support_assist.md) | Email webhook → EDA → RH case create / AAP API gather / case update ([demo-support-assist](https://github.com/lennysh/ansible-playground/tree/main/demo-support-assist)) |
| Proxmox unexpected stop | [proxmox_rulebook.md](extensions/eda/rulebooks/proxmox_rulebook.md) | Custom `proxmox_monitor` source → start VM/LXC job template |

## Rulebooks (index)

| Rulebook | Source | Notes |
|----------|--------|-------|
| [opentrashmail_support_assist.yml](extensions/eda/rulebooks/opentrashmail_support_assist.yml) | `ansible.eda.webhook` | Customer email → Support Assist JTs — [guide](extensions/eda/rulebooks/opentrashmail_support_assist.md) |
| [proxmox_rulebook.yml](extensions/eda/rulebooks/proxmox_rulebook.yml) | `proxmox_monitor` | Unexpected VM/LXC stop → remediate — [guide](extensions/eda/rulebooks/proxmox_rulebook.md) |
| [webhook.yml](extensions/eda/rulebooks/webhook.yml) | `ansible.eda.webhook` | Dump every webhook payload (`debug`) |
| [hello_events.yml](extensions/eda/rulebooks/hello_events.yml) | `ansible.eda.range` | Minimal `run_playbook` smoke test |
| [demo_controller_rulebook.yml](extensions/eda/rulebooks/demo_controller_rulebook.yml) | `ansible.eda.range` | Minimal `run_job_template` smoke test |
| [process_down.yml](extensions/eda/rulebooks/process_down.yml) | `ansible.eda.alertmanager` | Alertmanager firing → restart playbook |
| [journald_events.yml](extensions/eda/rulebooks/journald_events.yml) | `ansible.eda.journald` | Print matching journald events |
| [kafka-test-rules.yml](extensions/eda/rulebooks/kafka-test-rules.yml) | `kafka` | Kafka topic smoke / shutdown |
| [local-test-rules.yml](extensions/eda/rulebooks/local-test-rules.yml) | `ansible.eda.watchdog` | Filesystem changes → pytest playbook |
| [git-hook-test-rules.yml](extensions/eda/rulebooks/git-hook-test-rules.yml) | `ansible.eda.webhook` | Git hook payload → pytest |
| [git-hook-deploy-rules.yml](extensions/eda/rulebooks/git-hook-deploy-rules.yml) | `ansible.eda.webhook` | Git hook payload → CI playbook |
| [github-ci-cd-rules.yml](extensions/eda/rulebooks/github-ci-cd-rules.yml) | Azure Service Bus | GitHub PR events → CI |

## Quick start (CLI)

```bash
# Example: webhook dump on port 5001
ansible-rulebook \
  --rulebook extensions/eda/rulebooks/webhook.yml \
  -i localhost, \
  --verbose

# OpenTrashmail / Support Assist (edit vars first)
cp extensions/eda/rulebooks/vars/opentrashmail_support_assist.example.yml /tmp/otm-vars.yml
ansible-rulebook \
  --rulebook extensions/eda/rulebooks/opentrashmail_support_assist.yml \
  --vars /tmp/otm-vars.yml \
  -i localhost, \
  --verbose
```

Custom sources under `extensions/eda/plugins/event_source/` must be on `ANSIBLE_LIBRARY` / decision-environment paths (or shipped in a collection) so `ansible-rulebook` can load them — see [extensions/eda/README.md](extensions/eda/README.md).

## Related repos

- [cheat-sheets](https://github.com/lennysh/cheat-sheets) — copy-paste notes (AAP, Automation Orchestrator, OpenShift, …)
- [ansible-playground](https://github.com/lennysh/ansible-playground) — playbooks and AAP Config-as-Code (including Support Assist JTs)
- [OpenTrashmail](https://github.com/HaschekSolutions/opentrashmail) — trashmail + per-address webhooks used by the email demo

