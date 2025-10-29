# Puppet task for executing Ansible role: ansible_role_nodejs
# This script runs the entire role via ansible-playbook

$ErrorActionPreference = 'Stop'

# Determine the ansible modules directory
if ($env:PT__installdir) {
  $AnsibleDir = Join-Path $env:PT__installdir "lib\puppet_x\ansible_modules\ansible_role_nodejs"
} else {
  # Fallback to Puppet cache directory
  $AnsibleDir = "C:\ProgramData\PuppetLabs\puppet\cache\lib\puppet_x\ansible_modules\ansible_role_nodejs"
}

# Check if ansible-playbook is available
$AnsiblePlaybook = Get-Command ansible-playbook -ErrorAction SilentlyContinue
if (-not $AnsiblePlaybook) {
  $result = @{
    _error = @{
      msg = "ansible-playbook command not found. Please install Ansible."
      kind = "puppet-ansible-converter/ansible-not-found"
    }
  }
  Write-Output ($result | ConvertTo-Json)
  exit 1
}

# Check if the role directory exists
if (-not (Test-Path $AnsibleDir)) {
  $result = @{
    _error = @{
      msg = "Ansible role directory not found: $AnsibleDir"
      kind = "puppet-ansible-converter/role-not-found"
    }
  }
  Write-Output ($result | ConvertTo-Json)
  exit 1
}

# Build extra-vars from PT_* environment variables
$ExtraVars = @{}
if ($env:PT_npm_config_prefix) {
  $ExtraVars['npm_config_prefix'] = $env:PT_npm_config_prefix
}
if ($env:PT_nodejs_version) {
  $ExtraVars['nodejs_version'] = $env:PT_nodejs_version
}
if ($env:PT_npm_config_unsafe_perm) {
  $ExtraVars['npm_config_unsafe_perm'] = $env:PT_npm_config_unsafe_perm
}
if ($env:PT_nodejs_npm_global_packages) {
  $ExtraVars['nodejs_npm_global_packages'] = $env:PT_nodejs_npm_global_packages
}
if ($env:PT_nodejs_package_json_path) {
  $ExtraVars['nodejs_package_json_path'] = $env:PT_nodejs_package_json_path
}
if ($env:PT_nodejs_generate_etc_profile) {
  $ExtraVars['nodejs_generate_etc_profile'] = $env:PT_nodejs_generate_etc_profile
}

$ExtraVarsJson = $ExtraVars | ConvertTo-Json -Compress

# Execute ansible-playbook with the role
Push-Location $AnsibleDir
try {
  ansible-playbook playbook.yml `
    --extra-vars $ExtraVarsJson `
    --connection=local `
    --inventory=localhost, `
    2>&1 | Write-Output
  
  $ExitCode = $LASTEXITCODE
  
  if ($ExitCode -eq 0) {
    $result = @{
      status = "success"
      role = "ansible_role_nodejs"
    }
  } else {
    $result = @{
      status = "failed"
      role = "ansible_role_nodejs"
      exit_code = $ExitCode
    }
  }
  
  Write-Output ($result | ConvertTo-Json)
  exit $ExitCode
}
finally {
  Pop-Location
}
