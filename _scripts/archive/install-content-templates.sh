#!/usr/bin/env bash
set -eu
if [ ! -f _config.yml ] || [ ! -d _projects ]; then
  echo "Run from the Jekyll repository root." >&2; exit 1
fi
mkdir -p _templates
if [ ! -e _templates/film.md ]; then
cat > _templates/film.md <<'PORTFOLIO_TEMPLATE_EOF'
---
title:
layout: project
subtitle:
year:
status:
medium: Moving Image
format:
duration:
dimensions:
edition:
role:
collaborators: []
credits: []
technical: {}
exhibitions: []
awards: []
publications: []
links: []
thumbnail:
vimeo_embed:
aspect_ratio: "16/9"
gallery_mode: sequential
images: []
order: 10
featured: false
featured_order:
current: false
categories:
  - moving
---

<!-- Add the project statement here. Add genre categories as appropriate. -->
PORTFOLIO_TEMPLATE_EOF
else
  echo 'Preserving existing _templates/film.md'
fi
if [ ! -e _templates/photographic-series.md ]; then
cat > _templates/photographic-series.md <<'PORTFOLIO_TEMPLATE_EOF'
---
title:
layout: project
subtitle:
year:
status:
medium:
format:
duration:
dimensions:
edition:
role:
collaborators: []
credits: []
technical: {}
exhibitions: []
awards: []
publications: []
links: []
thumbnail:
vimeo_embed:
aspect_ratio: "16/9"
gallery_mode: sequential
images:
  - src:
    title:
    year:
    medium:
    dimensions:
    edition:
    caption:
    alt:
order: 10
featured: false
featured_order:
current: false
categories:
  - still
---

<!-- Set each src to an actual image path; duplicate the image entry for each photograph in viewing order. -->
PORTFOLIO_TEMPLATE_EOF
else
  echo 'Preserving existing _templates/photographic-series.md'
fi
if [ ! -e _templates/individual-artwork.md ]; then
cat > _templates/individual-artwork.md <<'PORTFOLIO_TEMPLATE_EOF'
---
title:
layout: project
subtitle:
year:
status:
medium:
format:
duration:
dimensions:
edition:
role:
collaborators: []
credits: []
technical: {}
exhibitions: []
awards: []
publications: []
links: []
thumbnail:
vimeo_embed:
aspect_ratio: "16/9"
gallery_mode: sequential
images: []
order: 10
featured: false
featured_order:
current: false
categories:
  - still
---

<!-- Set thumbnail to the artwork path. Add the artwork statement here. -->
PORTFOLIO_TEMPLATE_EOF
else
  echo 'Preserving existing _templates/individual-artwork.md'
fi
if [ ! -e _templates/mixed-media.md ]; then
cat > _templates/mixed-media.md <<'PORTFOLIO_TEMPLATE_EOF'
---
title:
layout: project
subtitle:
year:
status:
medium:
format:
duration:
dimensions:
edition:
role:
collaborators: []
credits: []
technical: {}
exhibitions: []
awards: []
publications: []
links: []
thumbnail:
vimeo_embed:
aspect_ratio: "16/9"
gallery_mode: sequential
images:
  - src:
    title:
    year:
    medium:
    dimensions:
    edition:
    caption:
    alt:
order: 10
featured: false
featured_order:
current: false
categories: []
---

<!-- Supply the Vimeo player URL and image paths as applicable. Remove unused image entries. -->
PORTFOLIO_TEMPLATE_EOF
else
  echo 'Preserving existing _templates/mixed-media.md'
fi
if [ ! -e _templates/current-project.md ]; then
cat > _templates/current-project.md <<'PORTFOLIO_TEMPLATE_EOF'
---
title:
layout: project
subtitle:
year:
status:
medium:
format:
duration:
dimensions:
edition:
role:
collaborators: []
credits: []
technical: {}
exhibitions: []
awards: []
publications: []
links: []
thumbnail:
vimeo_embed:
aspect_ratio: "16/9"
gallery_mode: sequential
images: []
order: 10
featured: false
featured_order:
current: false
---

<!-- Add the research or production description here. For existing portfolio works, set current: true in the existing project instead. -->
PORTFOLIO_TEMPLATE_EOF
else
  echo 'Preserving existing _templates/current-project.md'
fi
if [ ! -e _templates/teaching-article.md ]; then
cat > _templates/teaching-article.md <<'PORTFOLIO_TEMPLATE_EOF'
---
title:
layout: resource
subtitle:
summary:
updated:
categories: []
order: 10
vimeo_embed:
aspect_ratio: "16/9"
downloads: []
links: []
---

<!-- Write the instructional article here using Markdown headings, images, tables and code blocks. -->
PORTFOLIO_TEMPLATE_EOF
else
  echo 'Preserving existing _templates/teaching-article.md'
fi
if [ ! -e _templates/teaching-video.md ]; then
cat > _templates/teaching-video.md <<'PORTFOLIO_TEMPLATE_EOF'
---
title:
layout: resource
subtitle:
summary:
updated:
categories: []
order: 10
vimeo_embed:
aspect_ratio: "16/9"
downloads: []
links: []
---

<!-- Supply the custom Vimeo iframe src URL and add accompanying instructional text here. -->
PORTFOLIO_TEMPLATE_EOF
else
  echo 'Preserving existing _templates/teaching-video.md'
fi
if [ ! -e _templates/teaching-download.md ]; then
cat > _templates/teaching-download.md <<'PORTFOLIO_TEMPLATE_EOF'
---
title:
layout: resource
subtitle:
summary:
updated:
categories: []
order: 10
vimeo_embed:
aspect_ratio: "16/9"
downloads:
  - title:
    path:
links: []
---

<!-- Upload the file to downloads/ and supply its title and site-relative path before publishing. -->
PORTFOLIO_TEMPLATE_EOF
else
  echo 'Preserving existing _templates/teaching-download.md'
fi
if [ ! -e _templates/README.md ]; then
cat > _templates/README.md <<'PORTFOLIO_TEMPLATE_EOF'
# Content starter templates

Copy a template into `_projects/`, `_current/` or `_resources/` with a unique lowercase hyphenated filename. Fill in title, category membership and relevant media paths before publishing. Remove blank image/download entries. Keep optional metadata blank until known. Do not edit original artwork files.

## Teaching categories

Use one or more of: `cinematography`, `production`, `post-production`, `sound`, `digital-imaging`, `workflows`, `courses`, `other`. Educational films intended as portfolio work belong in `_projects/` with `moving` and `educational` categories; instructional resources belong in `_resources/`.

## Metadata examples

```yaml
credits:
  - role: Director
    name: Ian Sexton
technical:
  acquisition:
  resolution:
  frame_rate:
  sound:
  exhibition_format:
exhibitions:
  - title:
    venue:
    year:
    url:
links:
  - title:
    url:
```

Use `gallery_mode: sequential`, `grid`, `masonry`, or `slideshow`. Vimeo URLs should be the iframe src, with literal ampersands rather than HTML entities. Preserve privacy hashes. Aspect ratios use CSS syntax such as `16/9` or `8/5`.

Homepage selection is managed independently in `_data/mosaic.yml`; featured fields are retained for compatibility. Preview with `bundle exec jekyll serve --host 0.0.0.0 --port 4000` (no LiveReload).
PORTFOLIO_TEMPLATE_EOF
else
  echo 'Preserving existing _templates/README.md'
fi
echo "Template library ready in _templates/"
