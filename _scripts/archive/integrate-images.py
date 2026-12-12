from pathlib import Path
import json, re

root = Path.cwd()
manifest = json.loads((root/'_data/image-manifest.json').read_text())
assert manifest and all('variants' in v for v in manifest.values())
for entry in manifest.values():
    for v in entry['variants'].values():
        if not (root/v['url'].lstrip('/')).is_file():
            raise SystemExit('Missing derivative: '+v['url'])
component = '''{%- assign ri_entry = site.data['image-manifest'][include.src] -%}
{%- assign ri_variants = ri_entry.variants -%}
{%- assign ri_preset = include.preset | default: 'thumbnail' -%}
{%- assign ri_image = ri_variants[ri_preset] -%}
{%- assign ri_keys = 'small,thumbnail' | split: ',' -%}
{%- if ri_preset == 'cover' -%}
  {%- assign ri_keys = 'small,thumbnail,cover' | split: ',' -%}
{%- elsif ri_preset == 'display' -%}
  {%- assign ri_keys = 'small,thumbnail,cover,display' | split: ',' -%}
{%- endif -%}
{%- assign ri_seen = '|' -%}
{%- capture ri_srcset -%}
  {%- for ri_key in ri_keys reversed -%}
    {%- assign ri_variant = ri_variants[ri_key] -%}
    {%- if ri_variant.url -%}
      {%- assign ri_token = ri_variant.width | prepend: '|' | append: '|' -%}
      {%- unless ri_seen contains ri_token -%}
        {%- unless ri_seen == '|' -%}, {% endunless -%}
        {{ ri_variant.url | relative_url }} {{ ri_variant.width }}w
        {%- assign ri_seen = ri_seen | append: ri_variant.width | append: '|' -%}
      {%- endunless -%}
    {%- endif -%}
  {%- endfor -%}
{%- endcapture -%}
<img{% if include.class %} class="{{ include.class | escape }}"{% endif %}
 src="{{ ri_image.url | default: include.src | relative_url | escape }}"
 alt="{{ include.alt | escape }}"
 {% if ri_image.url %}width="{{ ri_image.width }}" height="{{ ri_image.height }}"
 {% if ri_srcset != empty %}srcset="{{ ri_srcset | strip | escape }}" sizes="{{ include.sizes | default: '100vw' | escape }}"{% endif %}{% endif %}
 {% if include.priority %}loading="eager" fetchpriority="high"{% else %}loading="lazy"{% endif %} decoding="async">
'''
changes = {}
def replace_img(file, pattern, replacement):
    p=root/file
    s=p.read_text()
    if replacement in s: return
    result,n=re.subn(pattern,lambda m:replacement,s,flags=re.S)
    if n!=1: raise SystemExit(f'{file}: expected one image match, got {n}; no files changed')
    changes[p]=result
replace_img('index.html',r'<img\s+class="hero-image".*?>', '''{% include responsive-image.html src='/img/plovers.jpg' preset='display' class='hero-image' alt='Plovers' sizes='100vw' priority=true %}''')
replace_img('_includes/mosaic.html',r'<img\s+src="\{\{ image_path.*?>', '''{% assign mosaic_alt = item.alt | default: project.title | default: image_alt %}
                {% include responsive-image.html src=image_path preset='thumbnail' alt=mosaic_alt sizes='(min-width: 1200px) 330px, (min-width: 992px) 25vw, (min-width: 768px) 33vw, 50vw' %}''')
replace_img('_includes/gallery.html',r'<img\s+class="project-thumb".*?>', '''{% include responsive-image.html src=project.thumbnail preset='thumbnail' class='project-thumb' alt='' sizes='(min-width: 1400px) 440px, (min-width: 992px) 33vw, (min-width: 576px) 50vw, 100vw' %}''')
replace_img('_includes/category-card.html',r'<img\s+src="\{\{ category.cover.*?>', '''{% include responsive-image.html src=category.cover preset='cover' alt='' sizes='(min-width: 1400px) 440px, (min-width: 768px) 33vw, 100vw' %}''')
replace_img('_layouts/project.html',r'<img\s+class="project-image".*?>', '''{% include responsive-image.html src=page.thumbnail preset='display' class='project-image' alt=page.title sizes='(min-width: 1400px) 1320px, 100vw' priority=true %}''')
replace_img('_includes/image-gallery.html',r'<img\s+src="\{\{ src.*?>', '''{% assign art_alt = image.alt | default: image.title | default: page.title %}
{% assign art_preset = 'display' %}
{% assign art_sizes = '(min-width: 1400px) 1320px, 100vw' %}
{% if mode == 'grid' %}
  {% assign art_preset = 'thumbnail' %}
  {% assign art_sizes = '(min-width: 768px) 33vw, 100vw' %}
{% elsif mode == 'masonry' %}
  {% assign art_preset = 'cover' %}
  {% assign art_sizes = '(min-width: 768px) 33vw, 100vw' %}
{% endif %}
{% include responsive-image.html src=src preset=art_preset alt=art_alt sizes=art_sizes %}''')
p=root/'_includes/image-gallery.html'
s=changes.get(p,p.read_text())
old='<a href="{{ src | relative_url }}"'
new='''{% assign art_entry = site.data['image-manifest'][src] %}
{% assign art_full = art_entry.variants.display.url | default: src %}
<a href="{{ art_full | relative_url | escape }}"'''
if old in s: changes[p]=s.replace(old,new,1)
elif new not in s: raise SystemExit('Gallery link not recognized; no files changed')
changes[root/'_includes/responsive-image.html']=component
for p,s in changes.items():
    p.write_text(s)
    print('Updated',p.relative_to(root))
print('Done. Original images and project metadata unchanged. Review git diff and build Jekyll.')
