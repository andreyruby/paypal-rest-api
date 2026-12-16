# Release process

1. Check documentation

```console
yard doc --no-cache --quiet && yard stats --list-undoc
```

1. Run and fix all warnings

```console
pip3 install codespell \
  && gem update --system \
  && bundle update && bundle update --bundler \
  && BUNDLE_GEMFILE=gemfiles/ci.gemfile bundle update \
  && BUNDLE_GEMFILE=gemfiles/ci.gemfile bundle update --bundler \
  && bundle exec rspec \
  && bundle exec rubocop -A \
  && codespell --skip="./sig,./doc,./coverage"
```

1. Update version number in VERSION file

1. Repeat

```console
bundle update \
  && BUNDLE_GEMFILE=gemfiles/ci.gemfile bundle update \
  && bundle exec rspec \
  && bundle exec rubocop -A \
  && codespell --skip="./sig,./doc,./coverage"
```

1. Add CHANGELOG, README notices, test them:

```console
mdl README.md RELEASE.md CHANGELOG.md
```

1. Checkout to new release branch

```console
git co -b "v$(cat "VERSION")"
```

1. Commit all changes.

```console
git add . && git commit -m "Release v$(cat "VERSION")"
git push origin "v$(cat "VERSION")"
```

1. Merge PR when all checks pass.

1. Add tag

```console
git checkout master
git pull --rebase origin master
git tag -a v$(cat "VERSION") -m v$(cat "VERSION")
git push origin master
git push origin --tags
```

1. Push new gem version

```console
gem build paypal-rest-api.gemspec
gem push paypal-rest-api-$(cat "VERSION").gem
```
