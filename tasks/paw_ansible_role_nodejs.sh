#!/bin/bash
set -e

# Puppet task for executing Ansible role: ansible_role_nodejs
# This script runs the entire role via ansible-playbook

# Determine the ansible modules directory
if [ -n "$PT__installdir" ]; then
  ANSIBLE_DIR="$PT__installdir/lib/puppet_x/ansible_modules/ansible_role_nodejs"
else
  # Fallback to /opt/puppetlabs/puppet/cache/lib/puppet_x/ansible_modules
  ANSIBLE_DIR="/opt/puppetlabs/puppet/cache/lib/puppet_x/ansible_modules/ansible_role_nodejs"
fi

# Check if ansible-playbook is available
if ! command -v ansible-playbook &> /dev/null; then
  echo '{"_error": {"msg": "ansible-playbook command not found. Please install Ansible.", "kind": "puppet-ansible-converter/ansible-not-found"}}'
  exit 1
fi

# Check if the role directory exists
if [ ! -d "$ANSIBLE_DIR" ]; then
  echo "{\"_error\": {\"msg\": \"Ansible role directory not found: $ANSIBLE_DIR\", \"kind\": \"puppet-ansible-converter/role-not-found\"}}"
  exit 1
fi

# Build extra-vars from PT_* environment variables
EXTRA_VARS="{"
FIRST=true
if [ -n "$PT_npm_config_prefix" ]; then
  if [ "$FIRST" = true ]; then
    FIRST=false
  else
    EXTRA_VARS="$EXTRA_VARS,"
  fi
  EXTRA_VARS="$EXTRA_VARS\"npm_config_prefix\": \"$PT_npm_config_prefix\""
fi
if [ -n "$PT_nodejs_version" ]; then
  if [ "$FIRST" = true ]; then
    FIRST=false
  else
    EXTRA_VARS="$EXTRA_VARS,"
  fi
  EXTRA_VARS="$EXTRA_VARS\"nodejs_version\": \"$PT_nodejs_version\""
fi
if [ -n "$PT_npm_config_unsafe_perm" ]; then
  if [ "$FIRST" = true ]; then
    FIRST=false
  else
    EXTRA_VARS="$EXTRA_VARS,"
  fi
  EXTRA_VARS="$EXTRA_VARS\"npm_config_unsafe_perm\": \"$PT_npm_config_unsafe_perm\""
fi
if [ -n "$PT_nodejs_npm_global_packages" ]; then
  if [ "$FIRST" = true ]; then
    FIRST=false
  else
    EXTRA_VARS="$EXTRA_VARS,"
  fi
  EXTRA_VARS="$EXTRA_VARS\"nodejs_npm_global_packages\": \"$PT_nodejs_npm_global_packages\""
fi
if [ -n "$PT_nodejs_package_json_path" ]; then
  if [ "$FIRST" = true ]; then
    FIRST=false
  else
    EXTRA_VARS="$EXTRA_VARS,"
  fi
  EXTRA_VARS="$EXTRA_VARS\"nodejs_package_json_path\": \"$PT_nodejs_package_json_path\""
fi
if [ -n "$PT_nodejs_generate_etc_profile" ]; then
  if [ "$FIRST" = true ]; then
    FIRST=false
  else
    EXTRA_VARS="$EXTRA_VARS,"
  fi
  EXTRA_VARS="$EXTRA_VARS\"nodejs_generate_etc_profile\": \"$PT_nodejs_generate_etc_profile\""
fi
EXTRA_VARS="$EXTRA_VARS}"

# Execute ansible-playbook with the role
cd "$ANSIBLE_DIR"
ansible-playbook playbook.yml \
  --extra-vars "$EXTRA_VARS" \
  --connection=local \
  --inventory=localhost, \
  2>&1

EXIT_CODE=$?

# Return JSON result
if [ $EXIT_CODE -eq 0 ]; then
  echo '{"status": "success", "role": "ansible_role_nodejs"}'
else
  echo "{\"status\": \"failed\", \"role\": \"ansible_role_nodejs\", \"exit_code\": $EXIT_CODE}"
fi

exit $EXIT_CODE
