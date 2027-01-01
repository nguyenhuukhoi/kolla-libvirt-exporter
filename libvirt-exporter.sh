#!/usr/bin/env bash
# Thin wrapper around "kolla-ansible <command> --playbook libvirt-exporter.yml".
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: KOLLA_VENV=/path/to/venv ./libvirt-exporter.sh ACTION -i INVENTORY [kolla-ansible options]

  precheck   validate variables, Ceph files, polkit and the port
  pull       pull the image on every compute
  config     write the configuration without touching the container
  deploy     write the configuration, test access, (re)create the container, verify
  check      verify the running exporter
  stop       stop the container
  destroy    remove the container and its generated configuration

Example:
  sudo KOLLA_VENV=/opt/kolla-venv ./libvirt-exporter.sh deploy -i ~/multinode -e @vars/site.yml
USAGE
}

action=${1:-}
[ $# -gt 0 ] && shift
playbook=libvirt-exporter.yml
case "$action" in
  precheck) command=prechecks ;;
  config)   command=genconfig ;;
  pull|deploy|check|stop) command=$action ;;
  destroy)  command=deploy; playbook=destroy.yml ;;
  *) usage; exit 1 ;;
esac

here=$(cd "$(dirname "$0")" && pwd)
venv=${KOLLA_VENV:-${VIRTUAL_ENV:-}}
[ -n "$venv" ] || { echo "Set KOLLA_VENV to the kolla-ansible virtualenv" >&2; exit 1; }
data=${KOLLA_ANSIBLE_DATA_FILES_PATH:-$venv/share/kolla-ansible}/ansible
[ -f "$data/library/kolla_container.py" ] || { echo "kolla-ansible not found in $data" >&2; exit 1; }

# Same variable precedence as the Kolla playbooks: group_vars next to the playbook.
ln -sfn "$data/group_vars" "$here/group_vars"
export PATH="$venv/bin:$PATH"
export ANSIBLE_LIBRARY="$data/library"
export ANSIBLE_MODULE_UTILS="$data/module_utils"
export ANSIBLE_FILTER_PLUGINS="$data/filter_plugins"
export ANSIBLE_ACTION_PLUGINS="$data/action_plugins"
export ANSIBLE_ROLES_PATH="$here/roles:$data/roles"

[ "$action" = stop ] && set -- --yes-i-really-really-mean-it "$@"
exec kolla-ansible "$command" --playbook "$here/$playbook" "$@"
