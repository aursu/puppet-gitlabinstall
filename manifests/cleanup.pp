# @summary Remove GitLab Omnibus repository leftovers from a host that does not run GitLab
#
# `gitlab::omnibus_package_repository` declares the Omnibus repository as
# `apt::source { 'gitlab_official_ce': }` (or `_ee`) on Debian and a `yumrepo`
# of the same title on RedHat, with a signing key `gitlab_ce.asc` /
# `gitlab_ee.asc`. When a host stops being a GitLab server that class stops
# being declared, but the files stay on disk — Puppet removes only what it is
# told to remove.
#
# ⚠ The GitLab signing key is rotated periodically, so an orphaned copy
# eventually expires. `apt update` then reports `EXPKEYSIG` and **silently
# reuses the previous index**, because apt exits 0 even when a repository fails
# verification. A host can sit in that state for months.
#
# ⚠ **Do not include this where GitLab is wanted.** It manages the same files
# `gitlabinstall::gitlab` declares, so a catalogue containing both fails to
# compile. That is deliberate: using `tidy` instead would compile and then
# flip-flop on every agent run.
#
# **Package removal is out of scope**, and so is `/var/opt/gitlab`. The package
# owns the repository data, commonly on its own filesystem, and that has to be
# dealt with deliberately rather than swept up by a cleanup class.
#
# `/etc/gitlab` is in scope, because leaving it is a liability rather than
# merely untidy: it holds `gitlab-secrets.json` — the database encryption keys,
# `secret_key_base`, the OTP key and the registry private key — plus whatever
# `config_backup/` has accumulated, which is a dated archive of the same
# secrets going back as far as the host has existed. On a host that no longer
# runs GitLab none of it protects anything, and all of it is still readable by
# root and by anything that can reach the host filesystem.
#
# @param repo
#   Remove the Omnibus apt/yum sources and signing keys. Both editions are
#   named; a host wanting one declares `gitlabinstall::gitlab` instead.
#
# @param config
#   Remove `/etc/gitlab` and everything under it, `config_backup/` included.
#
#   ⚠ **This requires `repo`, and the class refuses otherwise.** No GitLab
#   class declares a resource for `/etc/gitlab` — only a `$config_dir`
#   parameter default — so nothing makes this a duplicate declaration on a host
#   that genuinely runs GitLab. What does protect such a host is `$repo`: it
#   manages files `gitlabinstall::gitlab` also declares, so the catalogue fails
#   to compile before anything is applied. Setting `repo => false` while leaving
#   this on would remove that guard and quietly delete a running server's
#   configuration, so the combination is rejected at compile time instead.
#
# @example A cluster node, which does not run GitLab
#   include gitlabinstall::cleanup
#
# @example Keep everything, e.g. while a migration is in flight
#   class { 'gitlabinstall::cleanup':
#     repo   => false,
#     config => false,
#   }
class gitlabinstall::cleanup (
  Boolean $repo = true,
  Boolean $config = true,
) {
  if $config and !$repo {
    fail(join([
          'gitlabinstall::cleanup: config => true requires repo => true.',
          'The repo resources are what make this class fail to compile on a host',
          'that runs GitLab; without them, removing /etc/gitlab would delete a',
          'live configuration directory. Set config => false as well.',
    ], ' '))
  }

  if $repo {
    case $facts['os']['family'] {
      'Debian': {
        # Named explicitly rather than matched, so declaring this alongside
        # gitlabinstall::gitlab is a compile error rather than a runtime fight.
        file {
          [
            '/etc/apt/sources.list.d/gitlab_official_ce.list',
            '/etc/apt/sources.list.d/gitlab_official_ee.list',
          ]:
            ensure => absent,
        }

        # Two locations: older puppetlabs-apt used trusted.gpg.d, current ones
        # use keyrings/ with signed-by= in the source.
        file {
          [
            '/etc/apt/keyrings/gitlab_ce.asc',
            '/etc/apt/keyrings/gitlab_ee.asc',
            '/etc/apt/trusted.gpg.d/gitlab_ce.asc',
            '/etc/apt/trusted.gpg.d/gitlab_ee.asc',
          ]:
            ensure => absent,
        }

        # Owned by no package: do-release-upgrade comments out third-party
        # sources as it goes. Not covered if apt ever emits deb822 `.sources`.
        file {
          [
            '/etc/apt/sources.list.d/gitlab_official_ce.list.distUpgrade',
            '/etc/apt/sources.list.d/gitlab_official_ce.list.save',
            '/etc/apt/sources.list.d/gitlab_official_ee.list.distUpgrade',
            '/etc/apt/sources.list.d/gitlab_official_ee.list.save',
          ]:
            ensure => absent,
        }
      }
      'RedHat': {
        # gitlabinstall::gitlab declares a file resource for the active
        # edition's .repo to set mode 0600 — same deliberate conflict.
        file {
          [
            '/etc/yum.repos.d/gitlab_official_ce.repo',
            '/etc/yum.repos.d/gitlab_official_ee.repo',
          ]:
            ensure => absent,
        }
      }
      default: {
        # A cleanup class must never fail a catalogue on a host it does not
        # apply to.
      }
    }
  }

  if $config {
    # A file resource rather than a guarded `rm -rf` exec: this tree is small
    # (hundreds of small files), so Puppet's recursion is not the problem it
    # would be for the multi-gigabyte trees pxe::decommission deals with, and
    # a file resource is idempotent and reports what it removed.
    file { '/etc/gitlab':
      ensure  => absent,
      force   => true,
      recurse => true,
    }
  }
}
