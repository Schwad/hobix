# Hobix

<p align="center">
  <img alt="CI" src="https://github.com/Schwad/hobix/actions/workflows/ci.yml/badge.svg">
  <img alt="Ruby" src="https://img.shields.io/badge/ruby-%3E%3D%203.2-CC342D?logo=ruby&logoColor=white">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-blue.svg">
  <img alt="Version" src="https://img.shields.io/badge/version-0.7.0-orange.svg">
</p>

> *Hi, this is Hobix. Hobix is a weblahhging tool. It comes with a command-line and a buncha libraries.*  
> — why the lucky stiff

Hobix is _why’s command-line weblog and static-page tool: a small Ruby program that keeps your posts as YAML files, your layout as templates, and your published site as ordinary HTML. You write in Textile, run `hobix regen`, and upload a folder. No database. No admin panel required. Just a directory, a text editor, and the pleasant feeling of owning your own pages.

This repository is a revival of that tool. The original Hobix last moved around 2008. Ruby, YAML, and the standard library have all changed since then. The goal of this fork is to keep _why’s character and behaviour intact, while making Hobix install and run on modern Ruby again.

## What’s new in this revival

Hobix 0.7.0 is the same weblahhg, brought forward:

- Runs on current Ruby, including Ruby 4.1.
- Ships a gemspec and Gemfile so the old `setup.rb` path is no longer required.
- Loads the original Syck YAML dialect under Psych, including `!hobix.com,2004/...` tags, patch files, and older weblogs such as the bundled `school/` site.
- Replaces retired APIs (`File.exists?`, `File.makedirs`, taint checks, `Config::CONFIG`, positional `ERB.new`, and friends) with their modern equivalents.
- Declares the libraries that left the standard library: RedCloth, WEBrick, XML-RPC, REXML, and others.
- Adds a Minitest suite and GitHub Actions CI for the create / post / regenerate path.

The command names, directory layout, Quick templates, and Textile entries are still Hobix.

## Installation

You need Ruby 3.2 or newer. Ruby 4.1 is the version this revival is tested against.

```bash
git clone https://github.com/Schwad/hobix.git
cd hobix
bundle install
bundle exec ruby -Ilib bin/hobix
```

The first command with no arguments prints help. The first *real* command walks you through a short setup and writes `~/.hobixrc`.

To install the `hobix` executable onto your PATH:

```bash
bundle exec rake install
hobix
```

RedCloth is required for Textile. The `dbm` gem, used by the optional `DataMarsh` helper, needs GDBM development headers (`libgdbm-compat-dev` on Debian and Ubuntu).

## Quickstart

### 1. Meet Hobix

```bash
hobix blogs
```

On a first run Hobix asks for a username, whether to use `$EDITOR`, whether posting should rebuild the site, and a few personal details. Those answers live in `~/.hobixrc`.

### 2. Create a weblog

```bash
hobix create myblog ~/sites/myblog
```

Hobix shows the directory it is about to make, asks you to confirm, and offers optional modes such as Apache SSI or comments. Press Enter for the default static blog.

A new weblog looks like this:

```
~/sites/myblog
  hobix.yaml     configuration
  entries/       YAML posts, one file per entry
  skel/          templates
  htdocs/        generated site, plus your images and CSS
  lib/           optional local plugins
```

The default title is still “a bokononist asks”. Change it with:

```bash
hobix edit myblog
```

Set `link` to the public URL of the site, for example `https://you.github.io/myblog`.

### 3. Write entries

```bash
hobix post myblog helloWorld
hobix post myblog secondThoughts
```

`post` opens the entry as YAML in your editor. A new post looks like this:

```yaml
--- !hobix.com,2004/entry
title: Hello World
author: you
content: |
  Hello from Hobix. Textile gives you *emphasis*, "links":https://hobix.com/, and paragraphs.
```

Save the file. If `post upgen` is true in `~/.hobixrc`, Hobix rebuilds the site immediately.

List what you have written:

```bash
hobix list myblog
```

Entries are ordinary files under `entries/`. You can also write `entries/helloWorld.yaml` by hand and regenerate.

### 4. Build the static site

```bash
hobix regen myblog     # rebuild every page
hobix upgen myblog     # rebuild only what changed
```

Open `~/sites/myblog/htdocs/index.html`. Hobix also writes RSS, Atom, monthly archives, and an `!okay/news` YAML feed, according to the templates in `skel/`.

### 5. Theme the site

Templates live in `skel/`. The default set uses Hobix Quick templates: YAML files whose values are ERB snippets.

| Template | Role |
| --- | --- |
| `skel/index.html.quick-summary` | Front page |
| `skel/entry.html.quick` | One page per entry |
| `skel/monthly.html.quick-archive` | Monthly archives |
| `skel/yearly.html.quick-archive` | Yearly archives |
| `skel/index.xml.rss` | RSS 2.0 |
| `skel/index.atom.atom` | Atom |
| `skel/index.yaml.okaynews` | YAML feed |

Empty Quick templates use the built-in defaults. After the first generate, look at `hobix.out.quick` in the weblog root: that file is the full default theme, and you can copy pieces of it into a `skel/` template to override them.

A small override for the front page:

```yaml
# skel/index.html.quick-summary
title: <%= weblog.title %>
banner: |
  <h1><%= weblog.title %></h1>
  <p><%= weblog.tagline %></p>
```

Quick templates use `<+ part +>` to include another part, and ERB for Ruby. Entry bodies are Textile, rendered through RedCloth.

CSS and images belong in `htdocs/`. The default stylesheet is `htdocs/site.css`.

Hobix can also render `.erb` templates and `.redrum` templates (ERB, then Textile). Those output plugins are already listed in the default `hobix.yaml`.

### 6. Publish

The generated site is the `htdocs/` directory. Any static host will do.

For GitHub Pages, from the weblog directory:

```bash
hobix regen myblog
# copy or commit htdocs/ to the branch or folder GitHub Pages serves
```

If you set `git: true` in `hobix.yaml`, a regeneration will `git add`, commit, and `git push blahg master`. That is the original Hobix git publisher: it expects a remote named `blahg`. For GitHub Pages you can also keep the weblog in git yourself and publish `htdocs/` with your usual Pages workflow.

A tiny local preview:

```bash
ruby -run -e httpd ~/sites/myblog/htdocs -p 8080
```

## Configuration reference

### `~/.hobixrc`

Written on first run. Typical keys:

| Key | Meaning |
| --- | --- |
| `username` | Author id stored on new entries |
| `use editor` | If true, `post` and `edit` open `$EDITOR` |
| `post upgen` | If true, posting rebuilds changed pages |
| `personal` | `name`, `url`, and `email` for the author |
| `weblogs` | Map of short names to `hobix.yaml` paths |

`hobix add name /path/to/hobix.yaml` registers an existing weblog. `hobix del name` forgets the name and leaves the files alone. `hobix blogs` lists them.

### `hobix.yaml`

| Key | Meaning |
| --- | --- |
| `title` | Site title |
| `link` | Public URL of the weblog |
| `tagline` | Short subtitle |
| `copyright` | Optional copyright line |
| `authors` | Map of author ids to `name`, `url`, `email` |
| `linklist` | Sidebar links |
| `requires` | Plugins to load, such as storage and output modules |
| `entry_path` | Defaults to `entries` |
| `skel_path` | Defaults to `skel` |
| `output_path` | Defaults to `htdocs` |
| `lib_path` | Defaults to `lib` |
| `lastn` | How many entries appear on the front page |
| `sections` | Directory-level observe / ignore / sort rules |
| `git` | If true, regenerate commits and pushes to the `blahg` remote |

Default `requires`:

```yaml
requires:
  - hobix/storage/filesys
  - hobix/out/quick
  - hobix/out/erb
  - hobix/out/rss
  - hobix/out/okaynews
  - hobix/out/atom
```

Other plugins in this tree include RedRum output, RDF, tags, calendar, comments, trackbacks, ping, and replication. Load one by adding it to `requires`. Some of those plugins talk to services that no longer exist, or expect a CGI host; the core static path does not need them.

### Entry files

Each post is a YAML file named after its short name:

```yaml
--- !hobix.com,2004/entry
title: A Bokononist Asks
created: 2004-05-22 17:50:57 -04:00
author: _why
content: |
  Splayed with c.s.s, "a bokononist asks":http://bokononist.hobix.com/.
```

`author` must match a key in `hobix.yaml`’s `authors` map. Optional fields include `tagline`, `summary`, and `tags`.

### Command summary

```
hobix blogs
hobix create weblog-name /path/to/
hobix add weblog-name /path/to/hobix.yaml
hobix del weblog-name
hobix edit weblog-name
hobix post weblog-name [type] shortName
hobix list weblog-name [search/path]
hobix regen weblog-name
hobix upgen weblog-name
hobix patch weblog-name patch-name
```

`hobix` with no arguments prints this list.

## The school weblog

`school/` is a real Hobix site, assembled from the old hobix.com pages. After installing dependencies you can rebuild a copy:

```bash
cp -a school /tmp/hobix-school
ruby -Ilib -e 'require "hobix"; Hobix::Weblog.load("/tmp/hobix-school/hobix.yaml").regenerate'
```

## Development

```bash
bundle install
bundle exec rake test
```

CI runs the same suite on Ruby 4.1 and 4.0.

## Credits

Hobix was written by **why the lucky stiff**. The libraries, the command line, the Quick templates, the YAML weblog format, and the voice of the thing are his.

Further work in the original tree came from **MenTaLguY**, **Giulio Piancastelli** (RDF output), **Frederick Ros** (replication), **David Czarnecki** (Akismet), and the other contributors named in `doc/CHANGELOG` and the plugin headers.

This GitHub repository is **Nick Schwaderer’s** fork of the [schleyfox/hobix](https://github.com/schleyfox/hobix) mirror. The 0.7.0 revival keeps _why’s copyright and the original license.

Hobix is released under the MIT-style license in [`COPYING`](COPYING).

Goo\* luc\*
