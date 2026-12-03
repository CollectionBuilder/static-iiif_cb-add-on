# static_iiif 0.5.5 (copied library)

This folder is a copy of the [static_iiif](https://github.com/nakamura196/static_iiif)
gem, version 0.5.5. Jekyll loads it from `_plugins/`, so the site does
not need the gem in its `Gemfile`. The Rake task (`lib/static_iiif/rake_task.rb`) and the
command-line tool (`ruby _plugins/static_iiif/exe/static-iiif`) work from here too.

Do not edit these files. Send fixes to static_iiif (issue or pull request), then update
the copy with `ruby script/vendor_jekyll.rb <site>` in a checkout of static_iiif
(`--check` tells whether the copy matches). If the `Gemfile` also lists the `static_iiif`
gem, remove one of the two: Jekyll would load both.

License: MIT (see `LICENSE`).
