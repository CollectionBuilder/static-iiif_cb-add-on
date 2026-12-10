# static-iiif_cb-add-on

CollectionBuilder-CSV Add-on: Static IIIF

This repository provides template files to publish a CollectionBuilder-CSV collection as IIIF, with no image server, and to show the items in a IIIF viewer. The files in this directory structure can be copied directly into a CB-CSV repository to add the new features.

*note: only compatible with CB-CSV out of the box, not other templates.*

[日本語版はこちら (README.ja.md)](README.ja.md)

## Static IIIF

[IIIF](https://iiif.io/) is a set of open standards for sharing images of cultural heritage. A IIIF *manifest* describes one item and its images, so that any IIIF viewer ([Universal Viewer](https://universalviewer.io/), [Mirador](https://projectmirador.org/)) or tool can open the item from its URL.

CollectionBuilder can already show a manifest that someone else publishes. This add-on makes the manifests for your own items, when the site is built, from the metadata CSV you already have:

- **Manifests** ([IIIF Presentation 3](https://iiif.io/api/presentation/3.0/)) at `/iiif/3/<objectid>/manifest.json`, one per item. An item's images are found the way CollectionBuilder lists them: the item's `object_location`, or for a compound object the `object_location` of each child row, in order. No new columns are needed. The other fields in `_data/config-metadata.csv` become the manifest's metadata.
- **An item page layout** that shows the manifest in Universal Viewer, with a link to the manifest and a button to open it in Mirador.
- **Optional zoom for large images**: a Rake task writes [IIIF Image API](https://iiif.io/api/image/3.0/) level 0 files (a few fixed sizes, and tiles for images over 4000 px), so viewers can zoom into maps and scrolls. Static files only: GitHub Pages or any web server can host them.
- **Images on another IIIF server** (a library's or a university's) can be used too: put the image's `info.json` URL in `object_location`.

The work is done by the Jekyll plugin and Rake task of the [static_iiif](https://github.com/nakamura196/static_iiif) library, copied into `_plugins/static_iiif/`, so no gem needs to be installed. Its README has the full list of settings.

This cb-add-on contains:

| File | What it does |
| --- | --- |
| `_layouts/item/iiif.html` | item page layout: the item's manifest in Universal Viewer, and the download buttons |
| `_includes/feature/iiif-viewer.html` | Universal Viewer for any manifest, on item pages or content pages |
| `rakelib/generate_iiif.rake` | `rake generate_iiif`: optional level 0 image files for zooming; `rake iiif_sizes`: sizes of images on another IIIF server |
| `_plugins/static_iiif/` | a copy of the static_iiif library (see [The copied library](#the-copied-library)) |

## How To Use

Add to CB-CSV project:

- Start a CollectionBuilder-CSV project (or use your existing one!).
- Download this add-on to your computer (click "Code" > "Download ZIP", then unzip package).
- Copy all contents in the add-on (all files and folders except "README.md", "README.ja.md", "CLAUDE.md", "LICENSE" and the ".github" folder) and paste into your CollectionBuilder-CSV project. The folder structure in this add-on should match up with your CB-CSV template, adding new files in the correct places (do not delete or overwrite anything in your existing CB project!).
- Nothing else is needed: the `Gemfile` is not changed (see [Changes to Existing Files](#changes-to-existing-files)).

Build the site as usual. The manifests are written into `_site/iiif/3/`.

### Add to Item Pages

In your metadata CSV, set `display_template` to `iiif` for the items to show in the viewer:

```
objectid,parentid,title,object_location,display_template
map001,,Campus map,/objects/map001.jpg,iiif
```

For a compound object, set `iiif` on the parent row. Its child rows keep their own display templates.

An item gets a manifest when it has images in the site's `objects` folder. An item with a `manifest` field (a manifest published elsewhere) is shown from that field instead. An item with neither is shown like the `image` layout.

For a compound object, a link to `items/<item>.html#<child objectid>` (the form the search page uses for child rows) opens the viewer at that child's image.

### Embed on Content Page

Use the include on any page, with the `objectid` of an item, or the URL of any manifest:

```liquid
{% include feature/iiif-viewer.html objectid="map001" %}
{% include feature/iiif-viewer.html manifest="https://iiif.wellcomecollection.org/presentation/v3/b18035723" height="500" id="uv2" %}
```

Check the comments at the top of "_includes/feature/iiif-viewer.html" for the options.

### Zoom into Large Images (optional)

Without this step the manifests point at the image files themselves, which is enough for ordinary photographs. For large images (maps, scrolls, spreads with small print), install the libvips command-line tools (`brew install vips` on macOS, `apt-get install libvips-tools` on Ubuntu) and run:

```sh
rake generate_iiif
```

It writes `objects/iiif/3/<name>/` for each image in `objects/` that is listed in your metadata CSV's `object_location` column (template sample images not in your CSV are skipped). Commit these folders (if your `.gitignore` came from CB-CSV and ignores `objects/`, remove that line or `git add -f objects/`). Run it again after adding images: images that are up to date are skipped. The manifests use these folders automatically on the next build.

Check the comments at the top of "rakelib/generate_iiif.rake" for the options. Tiles add many files: measure the site (`du -shL _site`) if it is near your host's size limit (1 GB on GitHub Pages).

### Images on Another IIIF Server (optional)

If your images are already on a IIIF image server, write each image's `info.json` URL in `object_location` (in the item's row, or in each child row of a compound object):

```
objectid,parentid,title,object_location,display_template
doc001,,A letter,https://images.example.org/iiif/2/doc001_0001/info.json,iiif
```

A manifest needs each image's size, so read the info.json files once:

```sh
rake iiif_sizes
```

This writes `_iiif/services.csv`. Commit it, and run the command again after adding images (it reads only the new ones). At build time the plugin also fills in `image_small` and `image_thumb` from the server, so the rest of CollectionBuilder (browse cards, download button) keeps working.

## Changes to Existing Files

None. The library is loaded from `_plugins/static_iiif/`, and its Rake task uses `rake`, which CB-CSV's `Gemfile` already lists.

**Updating from an earlier version of this add-on**, which asked for the `static_iiif` gem in the `Gemfile`: delete those lines (the `group :jekyll_plugins do ... gem 'static_iiif' ... end` block) and run `bundle install`. Jekyll would otherwise load the library twice.

No edit to `_config.yml` is required: in a CollectionBuilder-CSV site (`_data/config-metadata.csv` present), `static_iiif` automatically maps `summary: description`, `rights: rightsstatement`, `homepage: items/%{objectid}.html`, `provider: true`, and `metadata_skip: [title, description, rightsstatement]` (and uses `lang:` from `_config.yml`, if set, as the language of the field labels).

To set the language of the field labels (`display_name` in `_data/config-metadata.csv`) or override any other option, add an optional `static_iiif:` block in `_config.yml`:

```yaml
static_iiif:
  manifests:
    language: en
```

The [static_iiif README](https://github.com/nakamura196/static_iiif#images-in-the-site) explains all available settings.

The manifests carry the site's full address (`url` + `baseurl` in `_config.yml`), as IIIF requires. Set `url` before you publish. `jekyll serve` uses `http://localhost:4000` by itself; open the site at that address, not at `127.0.0.1`, or the viewer will be sent to another address.

## The copied library

`_plugins/static_iiif/` is a copy of the [static_iiif](https://github.com/nakamura196/static_iiif) gem; its `README.md` names the version. Do not edit these files: send fixes to static_iiif (issue or pull request). To update, replace the whole folder with the one in the latest version of this add-on (or run `ruby script/vendor_jekyll.rb <your site>` in a checkout of static_iiif). The `copies` workflow (`.github/workflows/copies.yml`) checks on every pull request that the copy still matches that version of the gem.

## Example

- [cb-theme-test](https://nakamura196.github.io/cb-theme-test/) ([repository](https://github.com/nakamura196/cb-theme-test)): CB-CSV's demo collection with the same setup. The compound object [demo_013](https://nakamura196.github.io/cb-theme-test/items/demo_013.html) uses the `iiif` layout; its manifest is at [/iiif/3/demo_013/manifest.json](https://nakamura196.github.io/cb-theme-test/iiif/3/demo_013/manifest.json). Most images in the demo data are on other websites, so the site copies a few of them into `objects/`.
- [cb-ja-demo](https://nakamura196.github.io/cb-ja-demo/) ([repository](https://github.com/nakamura196/cb-ja-demo)): a Japanese/English collection, with a large tiled map.

## License

Code: MIT (see [LICENSE](LICENSE)).
Documentation (this README and README.ja.md): [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
The static_iiif library (`_plugins/static_iiif/`) is MIT. Universal Viewer (loaded from jsDelivr) is MIT.
