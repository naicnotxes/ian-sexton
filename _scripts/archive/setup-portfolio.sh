#!/usr/bin/env bash
set -euo pipefail
mkdir -p _layouts _includes _data _projects _current _resources css work about current teaching .github/workflows
python3 - <<'PY'
from pathlib import Path
import json

def put(p,s):
 p=Path(p); p.parent.mkdir(parents=True,exist_ok=True)
 if p.exists() and p.read_text()==s: return
 if p.exists(): raise SystemExit(f'Refusing to overwrite {p}; move it aside and rerun.')
 p.write_text(s)
put('_config.yml','''title: Ian Sexton
description: Filmmaker, artist, and educator.
url: https://www.ian-sexton.com
baseurl: ""
markdown: kramdown
plugins: [jekyll-seo-tag, jekyll-sitemap]
exclude: [Gemfile, Gemfile.lock, README.md, setup-portfolio.sh]
collections:
  projects:
    output: true
    permalink: /work/projects/:name/
  current:
    output: true
    permalink: /current/:name/
  resources:
    output: true
    permalink: /teaching/resources/:name/
defaults:
  - scope: {path: ""}
    values: {layout: default}
  - scope: {path: "", type: projects}
    values: {layout: project}
  - scope: {path: "", type: current}
    values: {layout: project}
  - scope: {path: "", type: resources}
    values: {layout: project}
''')
put('CNAME','www.ian-sexton.com\n')
put('_data/navigation.yml','- {title: Work, url: /work/}\n- {title: Current, url: /current/}\n- {title: Teaching, url: /teaching/}\n- {title: About, url: /about/}\n')
cats=['Moving','Still','Volumes','Fossils','Educational','Narrative','Documentary','Commercial','Experimental']
put('_data/categories.yml',''.join(f'- {{title: {c}, key: {c.lower()}}}\n' for c in cats))
put('_includes/header.html','''<header class="container-fluid px-4 py-4 d-flex flex-wrap align-items-center justify-content-between gap-3">
<a class="site-name" href="{{ '/' | relative_url }}">{{ site.title }}</a>
<nav aria-label="Main navigation" class="d-flex flex-wrap gap-3">{% for item in site.data.navigation %}<a href="{{ item.url | relative_url }}">{{ item.title }}</a>{% endfor %}</nav>
</header>''')
put('_includes/footer.html','<footer class="container py-5 text-secondary small">&copy; {{ site.time | date: "%Y" }} Ian Sexton</footer>')
put('_layouts/default.html','''<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">{% seo %}
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
<link rel="stylesheet" href="{{ '/css/style.css' | relative_url }}"></head><body>
{% include header.html %}<main>{{ content }}</main>{% include footer.html %}</body></html>''')
put('css/style.css','''body {background:#fff;color:#171717;font-family:Arial, sans-serif;line-height:1.65;}
a {color:inherit;text-underline-offset:.2em;} header a {text-decoration:none;} header a:hover {text-decoration:underline;}
.site-name {font-size:1.65rem;letter-spacing:.025em;} h1,h2 {font-weight:400;} h2 {font-size:1.5rem;}
.hero-image {display:block;width:100%;height:auto;} .prose {max-width:820px;margin-inline:auto;}
.mosaic {--bs-gutter-x:4px;--bs-gutter-y:4px;} .mosaic img,.project-thumb {display:block;width:100%;aspect-ratio:4/3;object-fit:cover;object-position:center;}
.video {width:100%;aspect-ratio:var(--video-ratio,16/9);border:0;display:block;} .project-card {text-decoration:none;} .project-card:hover {text-decoration:underline;}
''')
statement='''I lost the negative sometime in the early 2000s. I might find it again, perhaps in an old book, or an envelope in a forgotten drawer. Though by now my hope has dwindled. It exists only as a single print. A little 5x7 that sits in an overly large frame at my parent’s house. I should rescue it, reframe it… but I won’t.

It’s a straightforward black and white photograph. In one corner there was a young man with a small cart loading a vending machine. Opposite this, across the vast empty space of a mechanized, but quiet airport was Vlad. Looking into the future, as always. This poster of Lenin, face of the revolution, stares directly at this young man in his coveralls loading beverages into a kiosk. The joke is plain and a bit threadbare, but once encapsulated in all the angles and gradients of the airport atrium it feels grandiose.

For me, it drives at the crux of the photographic process. The pipeline from vision to image. Where all my calculations, guesswork, and accidental discoveries align in a way that borders the intangible.'''
bio='Ian Sexton is an internationally exhibited filmmaker and photographer located in Boston, Massachusetts. His works arrest and elongate photographic time by layering, compressing and extending the photographic instance. He received his MFA in Visual Arts from Lesley University as well as an MA in Media Arts from Emerson College. His undergraduate work was done at the University of Rhode Island where he received a BFA in Studio Art and a BA in Political Science. He has taught courses at Boston University, Emerson College, and Harvard University. He is currently a faculty member in Digital Media at UMass Lowell.'
put('_includes/statement.html','<h2>Artist Statement</h2>\n'+''.join('<p>'+p+'</p>\n' for p in statement.split('\n\n')))
put('_includes/bio.html','<h2>About</h2>\n<p>'+bio+'</p>\n')
images=['volumes/thesis-6.jpg','ntsa/2_post-industrial_service_economics.jpg','lightscapes/lightscape-045.jpg','manifestations/007_7.JPG']+['film_stills/'+x for x in ['gait.png','lagoon.png','mnemonical.png','frequency_response_edited.jpg','wonderland_edited.png','katherine_edited.jpg','show_reel.png','flight_test_edited.jpg']]
put('_data/mosaic.yml',''.join('- /img/'+x+'\n' for x in images))
put('index.html','''---
title: Home
---
<img class="hero-image" src="{{ '/img/plovers.jpg' | relative_url }}" alt="Plovers">
<section class="container py-5"><div class="prose">{% include statement.html %}</div></section>
<section class="container" aria-label="Selected work"><div class="row mosaic row-cols-2 row-cols-md-3 row-cols-lg-4">{% for image in site.data.mosaic %}<div class="col"><img src="{{ image | relative_url }}" alt="{{ image | split: '/' | last | split: '.' | first | replace: '_', ' ' | replace: '-', ' ' | escape }}" loading="lazy"></div>{% endfor %}</div></section>
<section class="container py-5"><div class="prose">{% include bio.html %}</div></section>
''')
put('_includes/gallery.html','''<div class="row g-3 row-cols-2 row-cols-md-3">{% for project in include.items %}<div class="col"><a class="project-card" href="{{ project.url | relative_url }}">{% if project.thumbnail %}<img class="project-thumb" src="{{ project.thumbnail | relative_url }}" alt="" loading="lazy">{% endif %}<div class="py-2">{{ project.title | escape }}</div></a></div>{% endfor %}</div>''')
put('_layouts/project.html','''---
layout: default
---
<article class="container py-4"><h1>{{ page.title | escape }}</h1>
{% if page.vimeo_embed %}<iframe class="video my-4" style="--video-ratio: {{ page.aspect_ratio | default: '16/9' | escape }}" src="{{ page.vimeo_embed | escape }}" title="{{ page.title | escape }}" allow="autoplay; fullscreen; picture-in-picture; encrypted-media" allowfullscreen></iframe>{% elsif page.thumbnail %}<img class="img-fluid my-4" src="{{ page.thumbnail | relative_url }}" alt="{{ page.title | escape }}">{% endif %}
<div class="prose">{% if page.year or page.duration or page.medium %}<p class="text-secondary">{{ page.year }} {{ page.medium }} {{ page.duration }}</p>{% endif %}{{ content }}</div></article>''')
put('work/index.html','''---
title: Work
---
<section class="container py-4"><h1>Work</h1><nav class="d-flex flex-wrap gap-3 my-4" aria-label="Work categories">{% for category in site.data.categories %}<a href="{{ '/work/' | append: category.key | append: '/' | relative_url }}">{{ category.title }}</a>{% endfor %}</nav>{% assign items = site.projects | sort: 'title' %}{% include gallery.html items=items %}</section>''')
for c in cats:
 put(f'work/{c.lower()}/index.html','---\ntitle: '+c+'\ncategory: '+c.lower()+'\n---\n'+'''<section class="container py-4"><a href="{{ '/work/' | relative_url }}">Work</a><h1 class="my-3">{{ page.title }}</h1>{% assign items = site.projects | where_exp: 'p', 'p.categories contains page.category' | sort: 'title' %}{% include gallery.html items=items %}</section>''')
put('about/index.html','---\ntitle: About\n---\n<section class="container py-4"><div class="prose">{% include bio.html %}{% include statement.html %}</div></section>')
for path,title,collection in [('current','Current Projects','current'),('teaching','Teaching','resources')]:
 put(path+'/index.html','---\ntitle: '+title+'\n---\n<section class="container py-4"><h1>{{ page.title }}</h1>{% assign items = site.'+collection+' %}{% include gallery.html items=items %}</section>')
put('_projects/example.md','''---
title: Example project
published: false
categories: [moving, experimental]
thumbnail: /img/film_stills/gait.png
vimeo_embed:
aspect_ratio: "16/9"
---
Add a description here. Rename this file and set published: true when ready.
''')
put('404.html','---\ntitle: Page not found\npermalink: /404.html\n---\n<section class="container py-5"><h1>Page not found</h1><a href="{{ \'/\' | relative_url }}">Return home</a></section>')
put('.github/workflows/deploy.yml','''name: Deploy Jekyll
on:
  push:
    branches: [main]
  workflow_dispatch:
permissions:
  contents: read
  pages: write
  id-token: write
concurrency:
  group: pages
  cancel-in-progress: false
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: ruby/setup-ruby@v1
        with:
          ruby-version: '3.4'
          bundler-cache: true
      - uses: actions/configure-pages@v5
        id: pages
      - run: bundle exec jekyll build --baseurl "${{ steps.pages.outputs.base_path }}"
        env:
          JEKYLL_ENV: production
      - uses: actions/upload-pages-artifact@v3
        with:
          path: _site
  deploy:
    needs: build
    runs-on: ubuntu-latest
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - uses: actions/deploy-pages@v4
        id: deployment
''')
print('Foundation created. Add original images under img/ and run Jekyll locally.')
PY
