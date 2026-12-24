# Snippets

Reusable bits of content for [Radiant CMS](https://github.com/radiant/radiant)
pages and layouts. This is
[radiant-snippets-extension](https://github.com/radiant/radiant-snippets-extension)
1.1.3 for Radiant on Rails 8, as the gem `radiant_snippets`. The old code is in
`legacy/`.

    gem "radiant_snippets", github: "dsatch/radiant-snippets-extension", branch: "rails8"

Radiant 8 already has the `snippets` table, so an upgraded site's snippets are
there as soon as the gem is. On a database without that table, copy and run the
migration.

## Usage

Designers and admins edit snippets under Design > Snippets. Put one on a page,
in a layout or in another snippet with:

    <r:snippet name="footer" />

As a double tag, what's between the tags goes where the snippet has
`<r:yield/>`:

    <r:snippet name="box">Lorem ipsum dolor...</r:snippet>

A snippet can have a text filter. `defaults.snippet.filter`, on the settings
page, is the one new snippets start with.

### Snippet files

A snippet can also be a file with the site's code:
`app/templates/snippets/footer.radius` is the snippet `footer`. A file is used
ahead of a snippet of the same name in the database. Design > Snippet Files
lists them, to read but not change.

## Changes from the old extension

Tags, settings, addresses and classes have their old names.

* A changed snippet file is used straight away, not after a restart.
* A snippet file's name can have a dot in it.

For developers: `admin.snippet` and `admin.snippet_file` have the old regions,
except that the list of files has no `new_button`.

## Tests

    bundle install
    bundle exec rake

## Acknowledgements

Snippets were part of Radiant CMS, by John W. Long, Sean Cribbs and the Radiant team, until Jim Gay moved them into an extension in 2012. John Muhl, Benny Degezelle and Andrew vonderLuft worked on it after that. Rails 8 version by Dean Satchell.

## Licence

MIT. See [LICENSE](LICENSE).
