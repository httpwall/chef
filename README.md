# httpwall

Installs the HTTPWall script from its signed repository on Debian, Ubuntu and the RHEL family, writes
`/etc/httpwall/httpwall.toml` when `node['httpwall']['config']` is set (checked with `httpwall config check`
first), and runs the services. Attributes: `channel` (stable or beta; default stable), `version` (empty: newest),
`config`.

Berksfile (Berkshelf wants a source even when every cookbook comes from git):

```ruby
source 'https://supermarket.chef.io'
cookbook 'httpwall', git: 'https://github.com/httpwall/chef.git', tag: 'v0.1.0'
```

Then `berks vendor cookbooks` (or `berks upload` to a Chef server) and the recipe `httpwall`.

The cookbook is MIT licensed; the script it installs is freeware under its EULA.
