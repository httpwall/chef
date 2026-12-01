name 'httpwall'
maintainer 'HTTPWall'
license 'MIT'
description 'Installs the HTTPWall L7 protection script from its signed repository'
version '0.1.0'
chef_version '>= 17'
%w(debian ubuntu redhat almalinux rocky centos fedora amazon).each { |p| supports p }
