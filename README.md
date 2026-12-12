# Ian Sexton — Portfolio Website

**Filmmaker, artist, and educator**  
Production domain: https://www.ian-sexton.com  
Repository: https://github.com/naicnotxes/ian-sexton

## 1. Purpose and design

A static portfolio for moving images, photography, current artistic research and teaching resources. The design uses a white background, monochromatic typography, a left-aligned site name and right-aligned navigation. Artwork supplies the visual emphasis. Jekyll generates HTML from Markdown, YAML and Liquid templates; Bootstrap 5.3.3 and `css/style.css` provide styling. Vimeo hosts video; images and downloadable resources are stored locally. No database or production application server is required.

## 2. Development environment

The GitHub Codespace has Ruby 3.4.9, RubyGems 3.6.9 and Bundler 2.6.9. The existing Gemfile uses Jekyll 4.4, WEBrick, jekyll-seo-tag and jekyll-sitemap.

```bash
cd /workspaces/ian-sexton
bundle install
bundle exec jekyll serve --host 0.0.0.0 --port 4000
```

Open the **Ports** tab in Codespaces and click the globe beside port 4000. The forwarded address depends on the Codespace. Keep the port private. Jekyll rebuilds on save; refresh the browser manually. **Do not enable LiveReload:** it caused slow page navigation in testing.

Stop the server with Ctrl+C. Restart after changing `_config.yml`. For stale output:

```bash
bundle exec jekyll clean
bundle exec jekyll serve --host 0.0.0.0 --port 4000
```

## 3. Repository organization

| Location | Purpose |
|---|---|
| `_config.yml` | Site URL, collections, defaults, plugins |
| `_layouts/default.html` | Shared HTML shell and Bootstrap |
| `_layouts/project.html` | Film, photography and mixed-media pages |
| `_layouts/collection.html` | Filtered portfolio galleries |
| `_layouts/resource.html` | Teaching articles and downloads |
| `_includes/header.html`, `footer.html` | Shared navigation and footer |
| `_includes/bio.html`, `statement.html` | Shared biography and artist statement |
| `_includes/mosaic.html`, `gallery.html` | Homepage and project galleries |
| `_includes/category-card.html`, `work-nav.html` | Portfolio navigation |
| `_includes/project-metadata.html`, `project-details.html` | Optional project information |
| `_includes/image-gallery.html`, `image-caption.html` | Photographic presentation |
| `_includes/vimeo.html` | Responsive Vimeo player |
| `_includes/profile.html` | CV, affiliations and contact |
| `_data/navigation.yml` | Main navigation |
| `_data/categories.yml` | Portfolio categories and covers |
| `_data/mosaic.yml` | Curated homepage images and project links |
| `_data/teaching.yml` | Teaching categories |
| `_data/profile.yml` | Professional information |
| `_projects/` | Individual artworks and films |
| `_current/` | Independent ongoing research |
| `_resources/` | Teaching materials |
| `css/style.css`, `js/gallery.js` | Shared styling and gallery interaction |
| `img/`, `downloads/` | Images and downloadable files |
| `.github/workflows/deploy.yml` | Intended GitHub Pages deployment workflow |
| `_site/` | Generated output; never edit directly or commit |

## 4. Portfolio organization

Main navigation: Work, Current, Teaching, About. The site name links home.

Work categories: Moving, Still, Volumes, Fossils, Educational, Narrative, Documentary, Commercial and Experimental. Moving and Still are primary visual entry points. Fossils and Volumes link directly to their photographic projects rather than an intermediate gallery. Other categories display projects whose `categories` list contains the corresponding key.

| Content | Public path |
|---|---|
| Home | `/` |
| Work index | `/work/` |
| Category | `/work/moving/` (etc.) |
| Individual artwork | `/work/projects/<filename>/` |
| Current index / research | `/current/`, `/current/<filename>/` |
| Teaching index / resource | `/teaching/`, `/teaching/resources/<filename>/` |
| About | `/about/` |

Keep project filenames stable to preserve URLs. A project can belong to multiple categories without duplication. Use numeric `order` values (10, 20, 30…) for curated sorting. Add categories to `_data/categories.yml` and create matching `work/<key>/index.html` with `layout: collection`, `title` and `category` front matter. A category can instead specify `url: /work/projects/fossils/` to link directly to a project. Existing legacy category URLs for Fossils and Volumes may still need redirects.

## 5. Adding a film

Create `_projects/my-film.md` using this starter. Replace the title and paths with real values; leave unknown fields blank. Do not publish a dummy Vimeo URL.

```yaml
---
title: My Film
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
categories:
  - moving
  - experimental
order: 140
thumbnail:
vimeo_embed:
aspect_ratio: "16/9"
credits: []
technical:
  acquisition:
  resolution:
  frame_rate:
  sound:
  exhibition_format:
exhibitions: []
awards: []
publications: []
links: []
images: []
gallery_mode: sequential
featured: false
current: false
---

Project description or artist statement.
```

From Vimeo's embed code, copy only the iframe `src` URL, preserving all parameters and privacy hashes. Convert HTML `&amp;` separators to ordinary `&` in YAML and quote the URL. The shared player handles the iframe; do not paste the Vimeo script. For example, Frequency Response uses:

```yaml
vimeo_embed: "https://player.vimeo.com/video/203740836?h=9076406579&autopause=0&player_id=0&app_id=58479"
aspect_ratio: "16/9"
thumbnail: /img/film_stills/frequency_response.jpg
```

Vimeo padding of 56.25% corresponds to 16:9; 62.5% to 8:5; 42.86% approximately to 21:9. Preserve the film's aspect ratio. Check Vimeo domain restrictions for both preview and production. Gallery pages use stills rather than multiple embedded players.

## 6. Adding photographic and mixed-media projects

Each series is one project with an ordered image list. A thumbnail is the gallery cover, not an extra artwork to display twice. A project may contain both a Vimeo embed and images.

```yaml
---
title: Fossils
layout: project
categories:
  - still
  - fossils
medium:
year:
order: 10
thumbnail: /img/collage/collage_01.jpg
gallery_mode: sequential
featured: false
current: false
images:
  - src: /img/collage/collage_01.jpg
    title:
    year:
    medium:
    dimensions:
    edition:
    caption:
    alt:
  - src: /img/collage/collage_02.jpg
    title:
    caption:
    alt:
---
```

This is an abbreviated example, not a replacement for the existing four-image Fossils file. Rearrange entries to curate the sequence. The upgraded template also supports legacy plain image paths. Use meaningful alt text when available.

| `gallery_mode` | Presentation |
|---|---|
| `sequential` | Default; large uncropped photographs in sequence |
| `grid` | Center-cropped thumbnails linked to originals |
| `masonry` | Multiple columns with original proportions |
| `slideshow` | Manual navigation, no autoplay |

Full-size images open in the browser. Preserve original artwork proportions on project pages.

### Existing series

| Series | Directory | Image count at last inventory |
|---|---|---:|
| Fossils | `img/collage/` | 4 |
| Lightscapes | `img/lightscapes/` | 10 |
| Manifestations | `img/manifestations/` | 12 |
| NTSA | `img/ntsa/` | 18 |
| Volumes | `img/volumes/` | 10 |

The miscellaneous directory is intentionally unclassified. Existing corrected project titles take precedence over directory names. Linux filenames are case-sensitive (including `.JPG`).

## 7. Detailed artwork information

Project-level fields include title, subtitle, year, status, medium, format, duration, dimensions, edition, role, collaborators, credits, technical specifications, exhibitions, awards, publications and links. Image entries support individual title, year, medium, dimensions, edition, caption and alt text. Write longer statements in the Markdown body. Blank fields should not render. Do not invent missing information.

Examples of structured fields:

```yaml
credits:
  - role: Director
    name:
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
awards: []
publications: []
```

Consult `_includes/project-details.html` before adding new structured fields or populating awards, publications and collaborators: the exact accepted entry shapes depend on the installed upgrade template. The repository's current source is authoritative.

## 8. Homepage and About

The homepage displays the full-width `img/plovers.jpg`, shared artist statement, twelve-image mosaic and shared biography. The mosaic is independently curated rather than generated from `featured` flags. Edit `_data/mosaic.yml`:

```yaml
- image: /img/volumes/thesis-6.jpg
  project: volumes
- image: /img/film_stills/frequency_response.jpg
  project: frequency-response
```

The project key matches the Markdown filename without its extension. Missing projects display unlinked images. Preserve the existing twelve entries unless intentionally changing the selection. The homepage must use `{% include mosaic.html %}` rather than the old inline loop, which converts YAML objects into invalid image URLs. The mosaic uses center-cropped 4:3 tiles with 4px gutters.

Edit `_includes/bio.html` and `_includes/statement.html` to update both Home and About. Edit `_data/profile.yml` for contact and CV:

```yaml
name: Ian Sexton
email:
cv:
affiliations: []
links: []
```

Set `cv: /downloads/ian-sexton-cv.pdf` only after uploading the file. Affiliations use `name`, `role`, `url`; links use `title`, `url`. Empty professional information remains hidden. Footer year is generated automatically.

## 9. Current projects

For an existing portfolio work, set `current: true` and optionally `status: In production`. The Current index includes these works without duplicating their project pages. For independent research, create `_current/<name>.md` using the project starter and `layout: project`. These entries appear separately as research and development when active portfolio works are also present. Do not mark a project current unless it is actually ongoing.

## 10. Teaching resources

Teaching is separate from Educational films. Empty teaching categories are intentionally hidden. Current categories are Cinematography (`cinematography`), Film Production (`production`), Post-production (`post-production`), Sound (`sound`), Digital Imaging (`digital-imaging`), Technical Workflows (`workflows`), Course Materials (`courses`) and Other Resources (`other`).

Create `_resources/<name>.md`:

```markdown
---
title: Exposure and Metering
layout: resource
subtitle:
summary:
updated:
categories:
  - cinematography
order: 10
vimeo_embed:
aspect_ratio: "16/9"
downloads: []
links: []
---

## Introduction

Write instructional content here.
```

Use at least one matching category key. Markdown supports headings, tables, code blocks and images. For local image links in Markdown use Liquid `relative_url` where appropriate. Download entries use `title` and `path`, e.g. `/downloads/exposure-worksheet.pdf`; external links use `title` and `url`. Upload actual files before linking. Create test resources later, then verify their index and detail pages. Remove test content before publication.

## 11. Testing and version control

```bash
bundle exec jekyll build
git status
git diff
git add .
git diff --cached --stat
git commit -m "Document portfolio architecture and content workflow"
```

Review staged files before committing. Do not commit credentials, generated `_site/`, backups, or private materials. Exclude setup and upgrade scripts from the published site; review `_config.yml` exclude list. If using starter templates later, exclude `_templates/` as well. Push with `git push origin main` only when ready for remote changes; a configured deployment workflow may publish immediately.

Test Home, Work, Moving, Still, Fossils, Volumes, Current, Teaching and About. Check direct Fossils/Volumes navigation, mosaic links, film playback (including unusual aspect ratios), all gallery modes, optional metadata, downloads and mobile navigation. Verify keyboard focus, image alt text and readable contrast. Inspect generated HTML for invalid paths. If an image is missing, compare its exact filename and confirm it exists in `_site/img/`.

## 12. Performance review (deferred)

After content population, inspect image sizes:

```bash
du -sh img/
find img -type f -printf '%s\t%p\n' | sort -nr | head -20 | numfmt --field=1 --to=iec
```

Preserve originals; create optimized derivatives for thumbnails and responsive display. Consider WebP, `srcset`, lazy loading and local Bootstrap hosting. CSS cropping does not reduce download size. Test browser network timings and mobile performance. For server diagnostics:

```bash
curl -s -o /dev/null -w 'HTTP %{http_code} TTFB %{time_starttransfer}s Total %{time_total}s\n' http://localhost:4000/work/
```

## 13. Deployment and custom domain (not yet verified)

The intended deployment uses GitHub Actions to build Jekyll and publish `_site` to GitHub Pages. Review `.github/workflows/deploy.yml`, ensure it installs the Gemfile dependencies, builds the site, uploads the Pages artifact and deploys with appropriate Pages permissions. In repository Settings → Pages, select GitHub Actions as the source. Check Actions logs after pushing to `main`.

The intended canonical configuration is `url: https://www.ian-sexton.com` and `baseurl: ""`. The project Pages address before custom-domain setup is `https://naicnotxes.github.io/ian-sexton/`; a preview deployment there may require a temporary `/ian-sexton` baseurl or a workflow override. Use `relative_url` for internal links and assets. With custom Actions deployment, the Pages settings are authoritative for the custom domain; a CNAME file alone does not configure it.

Keep Wix live until the replacement is tested. Verify domain ownership in GitHub, configure `www.ian-sexton.com` in Pages settings, then update DNS at the registrar. The www CNAME should target `naicnotxes.github.io` (not a repository path). Configure the apex domain using GitHub's current recommended DNS records if an apex-to-www redirect is desired. Preserve unrelated DNS records, especially email records. Enable HTTPS after DNS and certificate provisioning succeed. Verify both hostnames, canonical URLs, sitemap, Vimeo permissions and asset paths. Consult the official instructions before changing DNS: https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site

## 14. Development checkpoint — December 7, 2026

The core architecture is working in Codespaces based on owner testing: Jekyll, Bootstrap, shared layouts, film playback, photographic galleries, detailed project rendering, direct series navigation and corrected homepage mosaic. Current and Teaching frameworks are installed; teaching content is intentionally deferred. About supports optional professional information.

Resume in this order:

- [ ] Commit this README and any outstanding source changes.
- [ ] Populate remaining films, project descriptions and metadata; confirm classifications and titles.
- [ ] Create teaching test resources and populate current projects.
- [ ] Add CV, contact details and professional links when ready.
- [ ] Verify remaining mosaic links, category covers and legacy URLs.
- [ ] Optimize image sizes after content population.
- [ ] Complete mobile, accessibility and navigation testing.
- [ ] Verify GitHub Actions deployment and custom domain migration.

This manual reflects the supplied source snippets and reported successful tests, not a fresh repository inspection. Exact installed upgrade-script internals, deployment workflow and full metadata rendering have not been independently verified. No repository or DNS changes are made by this document.


## Practice and classification navigation

The Work page uses `_data/practices.yml` for Moving, Still and Spatial covers and `_data/selected-work.yml` for ordered project slugs. Projects use `practice: [moving]` (multiple values allowed) and `categories: [experimental]` for classifications. `_data/categories.yml` defines the practice associated with each classification. Add a collection page with matching `practice` and `category` front matter for new classifications. Older category documentation above is superseded by this section. Project URLs remain unchanged.

## Image optimization

Original images are maintained in `img/`.

Web-optimized WebP derivatives are generated in
`assets/images/` using `_scripts/optimize-images.py`.

The generated `_data/image-manifest.json` maps original
image paths to their optimized derivatives.

### Adding or replacing images

1. Place the original image in the appropriate img directory.
2. Reference the original path in project metadata.
3. Activate the Python virtual environment.
4. Run the image optimization utility.
5. Test the website locally.
6. Commit the original, derivatives and updated manifest.

Commands:

    source .venv/bin/activate
    python _scripts/optimize-images.py

The responsive-image include automatically selects
appropriate image resolutions.

Original images are excluded from the Jekyll build.
Do not reference original images directly in HTML.

The initial optimized production build occupied 43 MB,
including 42 MB of optimized image derivatives.
