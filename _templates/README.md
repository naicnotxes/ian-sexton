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
