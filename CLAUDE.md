# Notes for Claude Code

- `_plugins/static_iiif/` is a copy of the static_iiif gem (its `README.md` names the version).
  Never edit it here: fix the gem (https://github.com/nakamura196/static_iiif), then refresh the copy
  with `ruby script/vendor_jekyll.rb <this repository>` in a checkout of static_iiif (`--check` to verify).
