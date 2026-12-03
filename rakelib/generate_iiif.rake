# frozen_string_literal: true

###############################################################################
# TASKS: generate_iiif, iiif_sizes   (static-iiif_cb-add-on)
#
# generate_iiif (optional): makes IIIF Image API level 0 files for the images
# in "objects/" that are listed in the metadata CSV's object_location column:
# a few fixed sizes of each image, and tiles for images larger than 4000 px on
# the long side, in objects/iiif/3/<name>/. Viewers can then zoom into large
# images without an image server. Without this task the manifests point at the
# image files themselves, which is enough for ordinary photographs.
# Needs the libvips command-line tools (e.g. `brew install vips`,
# `apt-get install libvips-tools`).
#
# iiif_sizes: for images on another IIIF server (an info.json URL in
# object_location), reads each info.json once and keeps the sizes in
# _iiif/services.csv; it also keeps the sizes of the site's own images in
# _iiif/images.csv. Commit both. Options are passed on to the command:
#         rake "iiif_sizes[--refresh]"
#
# Both come from the static_iiif library (https://github.com/nakamura196/static_iiif),
# copied into _plugins/static_iiif/ (see the README there).
#
# Sizes: 90 and 200 px wide are the thumbnails Universal Viewer asks for;
# 256 and 1024 for other viewers.
#
# Usage:  rake generate_iiif
#         rake "generate_iiif[objects,objects/iiif/3,90;200;256;1024,4000,512,false]"
#         (input_dir, output_dir, sizes, tile_threshold (0 = never), tile_size, force)
#         rake iiif_sizes
###############################################################################

require_relative '../_plugins/static_iiif/lib/static_iiif/rake_task'

StaticIIIF::RakeTask.new(:generate_iiif) do |t|
  t.sizes = [90, 200, 256, 1024]
end

desc 'Read the sizes of images on other IIIF servers (and of the site\'s own) into _iiif/'
task :iiif_sizes, [:options] do |_t, args|
  ruby File.expand_path('../_plugins/static_iiif/exe/static-iiif', __dir__), 'sizes', *args[:options].to_s.split
end
