# HTTPWall from its signed repository (apt or dnf), its configuration and services.
channel = node['httpwall']['channel']
version = node['httpwall']['version']

case node['platform_family']
when 'debian'
  remote_file '/usr/share/keyrings/httpwall.gpg' do
    source "#{node['httpwall']['apt_url']}/httpwall.gpg"
    checksum node['httpwall']['keyring_sha256']
    mode '0644'
  end
  apt_repository 'httpwall' do
    uri node['httpwall']['apt_url']
    distribution channel
    components ['main']
    signed_by '/usr/share/keyrings/httpwall.gpg'
  end
when 'rhel', 'fedora', 'amazon'
  remote_file '/etc/pki/rpm-gpg/RPM-GPG-KEY-httpwall' do
    source "#{node['httpwall']['rpm_url']}/httpwall.asc"
    checksum node['httpwall']['key_asc_sha256']
    mode '0644'
  end
  yum_repository "httpwall-#{channel}" do
    description "HTTPWall (#{channel})"
    baseurl "#{node['httpwall']['rpm_url']}/#{channel}/$basearch"
    gpgcheck true
    repo_gpgcheck true
    gpgkey 'file:///etc/pki/rpm-gpg/RPM-GPG-KEY-httpwall'
  end
else
  raise "httpwall: no repository for #{node['platform_family']}; use get.httpwall.com --method static"
end

package 'httpwall' do
  if version.to_s.empty?
    action :upgrade
  else
    version(node['platform_family'] == 'debian' ? "#{version}-1" : version)
    action :install
  end
end

unless node['httpwall']['config'].to_s.empty?
  file '/etc/httpwall/httpwall.toml' do
    content node['httpwall']['config']
    owner 'root'
    group 'httpwall'
    mode '0640'
    verify '/usr/bin/httpwall config check --file %{path}'
    notifies :restart, 'service[httpwall]'
  end
end

%w(httpwall-firewall httpwall).each do |unit|
  service unit do
    action [:enable, :start]
  end
end
