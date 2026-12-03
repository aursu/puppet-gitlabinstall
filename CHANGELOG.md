# Changelog

All notable changes to this project will be documented in this file.

## Release 1.22.3

**Features**

**Bugfixes**

* `runner_registration`: `authentication_token` (property) and `registration_token` (parameter) are now `sensitive`. Until now, a token change printed `authentication_token changed '<old>' to '<new>'`, with both runner tokens in clear text, to the agent output and into the run report (`last_run_report.yaml`, PuppetDB). Change notices now show `[redacted]`.
* `runner_registration` provider: debug output (`--debug`) no longer contains runner tokens. The request bodies, `/runners/verify` responses and registration payloads are no longer logged. HTTP redirects work again: the redirect branch raised `NameError` (undefined `header`), and even without it the same request object, bound to its original path, was re-sent - so a redirect could never succeed. Now a new request of the same method is built for the (possibly relative) `Location`, with the headers and body copied.
* `runner_registration` provider: `config.toml` is written with mode `0600`. It holds the runner authentication token, and was world-readable (`0644`) before. Existing files get the new mode on the next change the provider writes.

**Known Issues**

## Release 1.22.2

**Features**

**Bugfixes**

* `File[internal_key]` in `gitlabinstall::external_registry` now sets `show_diff => false`. The file holds a private key - the agent host key (`source => "file://${hostprivkey}"`) or `registry_internal_key` - and Omnibus `gitlab-ctl reconfigure` can rewrite it with a key of its own, so the next agent run corrects it. Until now that correction printed the full diff of both private keys to the agent output and into the run report (`last_run_report.yaml`, PuppetDB). The diff is no longer shown; the `content changed` checksum line still is. `--no-show_diff` on the command line is not enough together with `--test`, so the fix belongs in the resource.

**Known Issues**

## Release 1.22.1

**Features**

**Bugfixes**

* The Omnibus yum repository (`gitlab_official_<edition>`, still declared by `puppet/gitlab`) now gets the signing-key URLs packages.gitlab.com serves today — `https://packages.gitlab.com/gpgkey/gpg.key`, `…/gpgkey/gitlab/3D645A26AB9FBD22.pub.gpg` and `…/gpgkey/gitlab/CB947AD886C8E8FD.pub.gpg` — set as `gpgkey` through a resource collector in `gitlabinstall::gitlab`. `puppet/gitlab` carries the old per-edition URLs (`…/gitlab/gitlab-ce/gpgkey`, …) in v10.3.0 and still in v11.1.0, so bumping it does not help. The existing `sslverify` override is folded into the same collector; `repo_sslverify => 0` still reaches the repository. The repository name and ownership are unchanged.

**Known Issues**

## Release 1.22.0

**Features**

* Added `gitlabinstall::cleanup` — takes the GitLab Omnibus repository and the `/etc/gitlab` configuration tree off a host that does not run GitLab. When a host stops being a GitLab server the classes stop being declared, but the files stay on disk; Puppet removes only what it is told to remove. The repository half matters because the GitLab signing key is rotated periodically, so an orphaned copy expires and `apt update` then reports `EXPKEYSIG` and **silently reuses the previous index** — apt exits 0 even when a repository fails verification. The `/etc/gitlab` half matters more: it holds `gitlab-secrets.json` (database encryption keys, `secret_key_base`, OTP key, registry private key) plus a `config_backup/` archive of the same secrets going back years, none of which protects anything once GitLab is gone. Both editions (`ce`, `ee`) are named, along with the `.list.distUpgrade` / `.list.save` residue `do-release-upgrade` leaves and the keyring in both `keyrings/` and the older `trusted.gpg.d/` location. **The package and `/var/opt/gitlab` remain out of scope** — repository data has to be dealt with deliberately. `config => true` requires `repo => true` and the class fails the catalogue otherwise, because the repo resources are the only thing that makes this class a duplicate declaration on a host genuinely running GitLab; without them the `/etc/gitlab` removal would silently delete a live configuration directory.

**Bugfixes**

**Known Issues**

## Release 1.21.1

**Bugfixes**

* Simplified the backup upload multipart guard to plain Puppet truthiness (`if $backup_multipart_chunk_size`) instead of a redundant `=~ NotUndef` match. No behavior change — for the `Optional[Integer]` value both treat only `undef` as "unset".

## Release 1.21.0

**Features**

* Added `backup_multipart_chunk_size` parameter (bytes) for the native backup upload — when set it emits `gitlab_rails['backup_multipart_chunk_size']`, so `gitlab-backup create` uploads the archive to S3 in multipart chunks instead of a single PUT. Useful when the destination (or a reverse proxy in front of it) caps request body size, or when the archive exceeds the 5 GB single-object limit. Undef leaves GitLab's default.

**Bugfixes**

**Known Issues**

## Release 1.20.0

**Features**

* Added GitLab native backup upload to S3-compatible storage — new `backup_upload_enable` / `backup_upload_connection` / `backup_upload_remote_directory` parameters set `gitlab_rails['backup_upload_connection']` + `backup_upload_remote_directory`, so `gitlab-backup create` uploads the tar to S3/MinIO with no extra tooling (no `mc`, no Docker) on the GitLab host
* Raised the `puppet/gitlab` dependency to `< 12.0.0` (supports the 11.x line) and updated `.fixtures.yml` to test against 11.0.0

**Bugfixes**

**Known Issues**

## Release 1.19.3

**Bugfixes**

* Fixed SSL certificate validation error for internal/self-signed CA certificates
  Added `strict => false` parameter to `tlsinfo::certpair` when using `cert_identity` lookup
  This allows certificates signed by internal CAs to work without strict Root CA validation

## Release 1.0.2

**Features**

Added `repo_sslverify` parameter into class `gitlabinstall::gitlab` in  order
to override global settings for this flag

**Bugfixes**

Added dependency of registry default path on gitlab package

**Known Issues**

## Release 1.1.0

**Features**

* added IP allowlist support
  see https://docs.gitlab.com/ee/administration/monitoring/ip_whitelist.html
* added Health Check support
  see https://docs.gitlab.com/ee/user/admin_area/monitoring/health_check.html
* added Relative URL support
  see https://docs.gitlab.com/omnibus/settings/configuration.html#configuring-a-relative-url-for-gitlab

**Bugfixes**

**Known Issues**

## Release 1.1.1

**Features**

**Bugfixes**

* Added ability to setup Nginx logging directory for GitLab if Nginx core is not
under module management

**Known Issues**

## Release 1.1.2

**Features**

* Added ability to export certificate that GitLab uses to sign the tokens

**Bugfixes**

**Known Issues**

## Release 1.1.3

**Features**

* Revised/reworked auth configuration

**Bugfixes**

**Known Issues**

## Release 1.1.4

**Features**

* Added ability to separate GitLab hostname and server name

**Bugfixes**

**Known Issues**

## Release 1.1.5

**Features**

* Return registry `internal_key` management back into gitlabinstall

**Bugfixes**

**Known Issues**

## Release 1.2.0

**Features**

* Added ability to setup LDAP settings

**Bugfixes**

**Known Issues**

## Release 1.2.1

**Features**

* Added additional LDAP settings

**Bugfixes**

**Known Issues**

## Release 1.3.0

**Features**

* Added authentication tokens
* Separated settinngs for external registry

**Bugfixes**

**Known Issues**

## Release 1.4.0

**Features**

* Added `access` and `ttl` properties into access token type

**Bugfixes**

**Known Issues**

## Release 1.5.0

**Features**

* Added postgresql tools setup
* Added template for tokens' map

**Bugfixes**

* Corrected name parameter for access field (not to start from slash /)
* Updated token validation (threshold should be less than ttl) if expire time
  is too close
* Changed dependency type for service cleanup
* Updated module dependencies

**Known Issues**

## Release 1.5.1

**Features**

**Bugfixes**

* Corrected nginx::resource::config resource
* Enable map directory management in case if token auth enabled

**Known Issues**

## Release 1.6.0

**Features**

* Added SMTP settings

**Bugfixes**

**Known Issues**

## Release 1.7.0

**Features**

**Bugfixes**

* set Gitlab['gitlab_workhorse']['listen_addr'] to avoid default socket location
  change to /var/opt/gitlab/gitlab-workhorse/sockets/socket

**Known Issues**

## Release 1.7.1

**Features**

**Bugfixes**

* Added dockerinstall into gitlabinstall::external_registry to avoid dependency errors

**Known Issues**

## Release 1.7.2

**Features**

**Bugfixes**

* Updated puppet/gitlab version depenndency

**Known Issues**

## Release 1.7.3

**Features**

**Bugfixes**

* Added `restorecon` command for workhorse socket to fix error
  [crit] 26914#26914: *1 connect() to unix:/var/opt/gitlab/gitlab-workhorse/socket failed (13: Permission denied) while connecting to upstream
* Added `gitlab-rake db:migrate` command to fix error described in
  https://forum.gitlab.com/t/upgrading-from-13-9-4-to-13-10-0-results-in-an-error-500/50685/2

**Known Issues**

## Release 1.8.0

**Features**

* Added GitLab Runner docker service installation
  (no Runner registration)

**Bugfixes**

**Known Issues**

## Release 1.8.1

**Features**

* Bugfix: decline empty array for runners service extra hosts

**Bugfixes**

**Known Issues**

## Release 1.9.0

**Features**

* Added runner registration

**Bugfixes**

**Known Issues**

## Release 1.9.1

**Features**

* Moved default SSL settings into parameters

**Bugfixes**

**Known Issues**

## Release 1.9.2

**Features**

* Upgraded default GitLab version to latest one [14.0.4]

**Bugfixes**

**Known Issues**

## Release 1.9.3

**Features**

* Upgraded default GitLab version to latest one [14.2.4]
* Added database_upgrade flag

**Bugfixes**

**Known Issues**

## Release 1.9.4

**Features**

* Added backup functionality for GitLab via cron job
* Upgraded default GitLab version to latest one [14.4.1]

**Bugfixes**

**Known Issues**

## Release 1.9.5

**Features**

* Added ability to setup custom artifact path
* Upgraded default GitLab version to latest one [14.10.0]
* PDK upgrade to version 2.3.0

**Bugfixes**

**Known Issues**

## Release 1.9.6

**Features**

* Added ability to specify version for jwt gem
  because latest versions (> 2.4.0 ) depend on Ruby >= 2.5
  that is not the case for Puppet 5.5

**Bugfixes**

**Known Issues**

## Release 1.9.7

**Features**

* Added ability to setup different ID for LDAP server provider

**Bugfixes**

**Known Issues**

## Release 1.9.8

**Features**

* Added Git data path into module parameters
* Upgraded default GitLab version to latest one [15.3.3]

**Bugfixes**

**Known Issues**

## Release 1.9.9

**Features**

* Upgraded default GitLab version to latest one [15.10.2]
* Upgraded default GitLab runner version to latest one [15.10.1]

**Bugfixes**

**Known Issues**

## Release 1.9.10

**Features**

**Bugfixes**

* Added auth_type => 'gitlab_or_ldap' into registry token data

**Known Issues**

## Release 1.9.12

**Features**

* Upgraded default GitLab version to latest 15.x [15.11.13]

**Bugfixes**

**Known Issues**

## Release 1.10.1

**Features**

* PDK upgrade to 3.0.0

**Bugfixes**

* Bugfix for load custom type 'runner_registration' by r10k

**Known Issues**

## Release 1.11.0

**Features**

* Added debug logic into runner_registration provider

**Bugfixes**

**Known Issues**

## Release 1.12.2

**Features**

* Added ability to use authentication_token

**Bugfixes**

**Known Issues**

## Release 1.13.0

**Features**

* Switched from lsys to lsys_postgrsql and lsys_nginx

**Bugfixes**

**Known Issues**

## Release 1.14.1

**Features**

* Added backup feature for configuration and old backup archives cleanup

**Bugfixes**

**Known Issues**

## Release 1.16.0

**Features**

* Updated the default Docker image for the runner.
* Added setup for the `plpgsql` extension and privileges for the `public` schema.
* Added support for Ubuntu systems in `params` class.
* Switched to a non-legacy fact for SELinux.
* Added the proper dependency for `/opt/gitlab` Mount resource.
* Added `max_connections` into postgresql config

**Bugfixes**

**Known Issues**

## Release 1.19.0

**Features**

* PDK upgrade
* Switch to openid_connect_signing_key instead of gitlab-registry.key

**Bugfixes**

* Fixed compatibility with newer nginx Puppet module

**Known Issues**

## Release 1.19.2

**Features**

* Switched to standard JWK Thumbprint for Key IDs
* Centralized all JWT creation and decoding logic into the RSATokenHelper class

**Bugfixes**

* Removed dependency on GitLab code
* run 'GRANT ALL ON SCHEMA public TO gitlab' unconditionally

**Known Issues**
