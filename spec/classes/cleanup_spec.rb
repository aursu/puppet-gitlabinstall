# frozen_string_literal: true

require 'spec_helper'

describe 'gitlabinstall::cleanup' do
  apt_sources = [
    '/etc/apt/sources.list.d/gitlab_official_ce.list',
    '/etc/apt/sources.list.d/gitlab_official_ee.list',
  ].freeze

  # Two locations, because puppetlabs-apt moved from trusted.gpg.d to keyrings/.
  apt_keys = [
    '/etc/apt/keyrings/gitlab_ce.asc',
    '/etc/apt/keyrings/gitlab_ee.asc',
    '/etc/apt/trusted.gpg.d/gitlab_ce.asc',
    '/etc/apt/trusted.gpg.d/gitlab_ee.asc',
  ].freeze

  # Left behind by do-release-upgrade, owned by no package.
  apt_residue = [
    '/etc/apt/sources.list.d/gitlab_official_ce.list.distUpgrade',
    '/etc/apt/sources.list.d/gitlab_official_ce.list.save',
    '/etc/apt/sources.list.d/gitlab_official_ee.list.distUpgrade',
    '/etc/apt/sources.list.d/gitlab_official_ee.list.save',
  ].freeze

  yum_repos = [
    '/etc/yum.repos.d/gitlab_official_ce.repo',
    '/etc/yum.repos.d/gitlab_official_ee.repo',
  ].freeze

  apt_paths = (apt_sources + apt_keys + apt_residue).freeze

  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      debian = os.match?(%r{^(ubuntu|debian)-})
      removed = debian ? apt_paths : yum_repos
      untouched = debian ? yum_repos : apt_paths

      it { is_expected.to compile.with_all_deps }

      context 'with default parameters' do
        it 'removes the leftover repository files for this package family' do
          removed.each do |path|
            is_expected.to contain_file(path).with_ensure('absent')
          end
        end

        it 'declares nothing for the other package family' do
          untouched.each do |path|
            is_expected.not_to contain_file(path)
          end
        end

        it 'removes /etc/gitlab and everything under it' do
          is_expected.to contain_file('/etc/gitlab')
            .with_ensure('absent')
            .with_force(true)
            .with_recurse(true)
        end
      end

      # A host mid-migration still wants the repository, so the cleanup has to
      # be switchable off rather than unconditional.
      context 'when everything is disabled' do
        let(:params) { { 'repo' => false, 'config' => false } }

        it { is_expected.to compile.with_all_deps }

        it 'declares no file resources at all' do
          (apt_paths + yum_repos + ['/etc/gitlab']).each do |path|
            is_expected.not_to contain_file(path)
          end
        end
      end

      context 'when only the config removal is disabled' do
        let(:params) { { 'config' => false } }

        it { is_expected.to compile.with_all_deps }
        it { is_expected.not_to contain_file('/etc/gitlab') }

        it 'still removes the repository files' do
          removed.each do |path|
            is_expected.to contain_file(path).with_ensure('absent')
          end
        end
      end

      # The repo resources are the only thing that makes this class fail to
      # compile on a host running GitLab, so dropping them while keeping the
      # /etc/gitlab removal must be refused rather than applied.
      context 'when the repo guard is removed but the config removal is left on' do
        let(:params) { { 'repo' => false, 'config' => true } }

        it { is_expected.to compile.and_raise_error(%r{config => true requires repo => true}) }
      end

      # Package removal is deliberately out of scope: a cleanup class must not
      # be able to take GitLab off a host and leave its data behind.
      it 'never removes a GitLab package' do
        ['gitlab-ce', 'gitlab-ee', 'gitlab-omnibus'].each do |pkg|
          is_expected.not_to contain_package(pkg)
        end
      end
    end
  end
end
