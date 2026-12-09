from pathlib import Path
import shutil, datetime, re
root=Path.cwd()
assert (root/'_layouts/project.html').is_file() and (root/'css/style.css').is_file(), 'Run from repository root'
files={}
files['_layouts/project.html']='''---
layout: default
---
<article class="container project-page">
  <header class="project-heading">
    <h1>{{ page.title | escape }}</h1>
    {% if page.subtitle and page.subtitle != empty %}<p>{{ page.subtitle | escape }}</p>{% endif %}
    {% include project-metadata.html %}
  </header>
  {% if page.vimeo_embed and page.vimeo_embed != empty %}
    {% include vimeo.html url=page.vimeo_embed ratio=page.aspect_ratio title=page.title %}
  {% elsif page.images == nil or page.images == empty %}
    {% if page.thumbnail and page.thumbnail != empty %}<img class="project-image" src="{{ page.thumbnail | relative_url }}" alt="{{ page.title | escape }}">{% endif %}
  {% endif %}
  {% assign description = content | strip %}
  {% if description != empty %}<div class="project-description">{{ content }}</div>{% endif %}
  {% if page.images and page.images != empty %}{% include image-gallery.html images=page.images mode=page.gallery_mode %}{% endif %}
  {% include project-details.html %}
  <div class="project-categories">{% for category in page.categories %}<a href="{{ '/work/' | append: category | append: '/' | relative_url }}">{{ category | capitalize }}</a>{% endfor %}</div>
</article>
<script src="{{ '/js/gallery.js' | relative_url }}" defer></script>
'''
files['_includes/project-metadata.html']='''{% assign fields = 'year,medium,format,duration,dimensions,edition,status,role' | split: ',' %}
<div class="project-meta">
{% for field in fields %}{% assign value = page[field] %}{% if value != nil and value != empty %}<span><span class="detail-label">{{ field | capitalize }}:</span> {{ value | escape }}</span>{% endif %}{% endfor %}
</div>
'''
files['_includes/project-details.html']='''{% capture details %}
{% assign sections = 'collaborators,credits,technical,exhibitions,awards,publications,links' | split: ',' %}
{% for section in sections %}
{% capture entries %}
{% if section == 'technical' %}
{% for pair in page.technical %}{% if pair[1] != nil and pair[1] != empty %}<li>{{ pair[0] | replace: '_', ' ' | capitalize | escape }}: {{ pair[1] | escape }}</li>{% endif %}{% endfor %}
{% else %}
{% for entry in page[section] %}
{% capture line %}{% if entry.title or entry.name or entry.role or entry.venue or entry.year or entry.url %}
{% if entry.role and entry.role != empty %}{{ entry.role | escape }}: {% endif %}
{% if entry.url and entry.url != empty %}<a href="{{ entry.url | escape }}">{{ entry.title | default: entry.name | default: entry.url | escape }}</a>{% else %}{{ entry.title | default: entry.name | escape }}{% endif %}
{% if entry.venue and entry.venue != empty %} &middot; {{ entry.venue | escape }}{% endif %}{% if entry.year and entry.year != empty %} &middot; {{ entry.year | escape }}{% endif %}
{% elsif entry.first == nil %}{{ entry | escape }}{% endif %}{% endcapture %}
{% assign line = line | strip %}{% if line != empty %}<li>{{ line }}</li>{% endif %}
{% endfor %}
{% endif %}
{% endcapture %}
{% assign entries = entries | strip %}{% if entries != empty %}<section><h2>{{ section | capitalize }}</h2><ul>{{ entries }}</ul></section>{% endif %}
{% endfor %}
{% endcapture %}
{% assign details = details | strip %}{% if details != empty %}<div class="project-details">{{ details }}</div>{% endif %}
'''
files['_includes/image-caption.html']='''{% capture caption %}
{% if include.image.title and include.image.title != empty %}<strong>{{ include.image.title | escape }}</strong>{% endif %}
{% assign fields = 'year,medium,dimensions,edition' | split: ',' %}
{% for field in fields %}{% assign value = include.image[field] %}{% if value != nil and value != empty %}<span>{{ field | capitalize }}: {{ value | escape }}</span>{% endif %}{% endfor %}
{% if include.image.caption and include.image.caption != empty %}<span>{{ include.image.caption | escape }}</span>{% endif %}
{% endcapture %}{% assign caption = caption | strip %}{% if caption != empty %}<figcaption>{{ caption }}</figcaption>{% endif %}
'''
files['_includes/image-gallery.html']='''{% assign mode = include.mode | default: 'sequential' %}
<div class="art-gallery art-gallery--{{ mode | escape }}" data-gallery="{{ mode | escape }}">
{% for image in include.images %}
{% assign src = image.src | default: image %}
<figure class="art-item">
<a href="{{ src | relative_url }}" class="art-open" target="_blank" rel="noopener" aria-label="View full image {{ forloop.index }}">
<img src="{{ src | relative_url }}" alt="{{ image.alt | default: image.title | default: page.title | escape }}" loading="lazy">
</a>
{% include image-caption.html image=image %}
</figure>
{% endfor %}
{% if mode == 'slideshow' %}<div class="art-controls" hidden><button type="button" data-prev>Previous</button><span aria-live="polite" data-count></span><button type="button" data-next>Next</button></div>{% endif %}
</div>
'''
files['js/gallery.js']='''document.querySelectorAll('[data-gallery]').forEach(g => {
  const items = [...g.querySelectorAll('.art-item')];
  if (g.dataset.gallery === 'slideshow' && items.length) {
    let index = 0;
    const controls = g.querySelector('.art-controls');
    const show = () => { items.forEach((item,i) => item.hidden = i !== index); controls.querySelector('[data-count]').textContent = `${index+1} / ${items.length}`; };
    controls.querySelector('[data-prev]').onclick = () => { index = (index+items.length-1)%items.length; show(); };
    controls.querySelector('[data-next]').onclick = () => { index = (index+1)%items.length; show(); };
    controls.hidden = false; show();
  }
});
'''
css='''
/* Detailed project galleries */
.detail-label { color:#666; }
.art-gallery { margin:2rem 0; }
.art-item { margin:0 0 2rem; }
.art-item img { display:block; width:100%; height:auto; }
.art-item figcaption { font-size:.9rem; color:#555; padding-top:.5rem; }
.art-item figcaption span,.art-item figcaption strong { display:block; }
.art-gallery--grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(min(100%,240px),1fr)); gap:1rem; }
.art-gallery--grid .art-open { display:block; aspect-ratio:4/3; overflow:hidden; }
.art-gallery--grid img { width:100%; height:100%; object-fit:cover; object-position:center; }
.art-gallery--masonry { columns:3 240px; column-gap:1rem; }
.art-gallery--masonry .art-item { break-inside:avoid; }
.art-gallery--slideshow img { max-height:75vh; object-fit:contain; }
.art-controls { display:flex; justify-content:space-between; align-items:center; }
.art-controls button { background:white; color:inherit; border:1px solid #aaa; padding:.4rem .8rem; }
.art-gallery [hidden] { display:none !important; }
.project-details { max-width:820px; margin:3rem auto; }
.project-details section { margin:2rem 0; }
.project-details ul { list-style:none; padding:0; }
'''
style=root/'css/style.css'
old=style.read_text()
if '/* Detailed project galleries */' not in old: files['css/style.css']=old.rstrip()+'\n'+css
fields={'subtitle':'','year':'','status':'','medium':'','format':'','duration':'','dimensions':'','edition':'','role':'','collaborators':' []','credits':' []','technical':' {}','exhibitions':' []','awards':' []','publications':' []','links':' []','images':' []','gallery_mode':' sequential'}
for p in sorted((root/'_projects').glob('*.md')):
    original=p.read_text(); match=re.match(r'\A---\s*\n(.*?)\n---(?=\n|$)',original,re.S)
    if not match: print('Skipped (no front matter):',p); continue
    front=match.group(1); additions=''.join('\n'+key+':'+value for key,value in fields.items() if not re.search(r'^'+re.escape(key)+r'\s*:',front,re.M))
    if additions: files[str(p.relative_to(root))]=original[:match.start(1)]+front+additions+original[match.end(1):]
backup=root.parent/(root.name+'-project-backup-'+datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f'))
for name,content in files.items():
    p=root/name
    if p.exists() and p.read_text()==content: continue
    if p.exists():
        dest=backup/name; dest.parent.mkdir(parents=True,exist_ok=True); shutil.copy2(p,dest)
    p.parent.mkdir(parents=True,exist_ok=True); p.write_text(content)
    print('Updated',name)
print('Backups of replaced files:',backup)
