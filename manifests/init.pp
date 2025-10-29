# paw_ansible_role_nodejs
# @summary Manage paw_ansible_role_nodejs configuration
#
# @param npm_config_prefix The directory for global installations.
# @param nodejs_version Version numbers from Nodesource: https://github.com/nodesource/distributions
# @param npm_config_unsafe_perm set explicitly to false, then installing as a non-root user will fail.
# @param nodejs_npm_global_packages Define a list of global packages to be installed with NPM.
# @param nodejs_package_json_path The path of a package.json file used to install packages globally.
# @param nodejs_generate_etc_profile Set to false if you need to handle this manually with a per-user install.
class paw_ansible_role_nodejs (
  String $npm_config_prefix = '/usr/local/lib/npm',
  String $nodejs_version = '16.x',
  String $npm_config_unsafe_perm = 'false',
  Array $nodejs_npm_global_packages = [],
  Optional[String] $nodejs_package_json_path = undef,
  String $nodejs_generate_etc_profile = 'true'
) {
  # Execute the Ansible role using PAR (Puppet Ansible Runner)
  par { 'paw_ansible_role_nodejs-main':
    ensure        => present,
    playbook      => "${settings::vardir}/lib/puppet_x/ansible_modules/ansible_role_nodejs/playbook.yml",
    playbook_vars => {
      'npm_config_prefix'           => $npm_config_prefix,
      'nodejs_version'              => $nodejs_version,
      'npm_config_unsafe_perm'      => $npm_config_unsafe_perm,
      'nodejs_npm_global_packages'  => $nodejs_npm_global_packages,
      'nodejs_package_json_path'    => $nodejs_package_json_path,
      'nodejs_generate_etc_profile' => $nodejs_generate_etc_profile,
    },
  }
}
