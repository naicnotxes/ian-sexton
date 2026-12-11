require 'yaml'
require 'fileutils'
require 'tmpdir'
abort 'Run from repository root' unless File.file?('_config.yml') && File.directory?('_projects')
backup = Dir.mktmpdir('ian-sexton-practices-')
def split_doc(path)
  s = File.read(path)
  m = s.match(/\A---\r?\n(.*?)^---[ \t]*\r?\n?(.*)\z/m)
  abort "Invalid front matter: #{path}" unless m
  [YAML.safe_load(m[1], permitted_classes: [Date, Time], aliases: true) || {}, m[2]]
end
require 'date'
changes = {}
old = YAML.safe_load(File.read('_data/categories.yml'))
practices = %w[moving still spatial].map do |key|
  source = old.find { |x| x['key'] == (key == 'spatial' ? 'volumes' : key) }
  {'title'=>key.capitalize,'key'=>key,'cover'=>source && source['cover']}
end
cats = %w[experimental narrative documentary commercial educational photography mixed-media].map do |key|
  {'title'=>key == 'mixed-media' ? 'Mixed Media' : key.capitalize,'key'=>key,'practices'=>[%w[photography mixed-media].include?(key) ? 'still' : 'moving']}
end
changes['_data/practices.yml'] = YAML.dump(practices)
changes['_data/categories.yml'] = YAML.dump(cats)
changes['_data/selected-work.yml'] = YAML.dump(%w[guardian volumes fossils wetlands lightscapes frequency-response]) unless File.exist?('_data/selected-work.yml')
def doc(data,body='')
  YAML.dump(data) + "---\n" + body
end
Dir.glob('_projects/*.md').each do |path|
  data,body=split_doc(path)
  key=File.basename(path,'.md')
  next if data.key?('practice')
  previous=Array(data['categories'])
  practice=previous & %w[moving still spatial]
  classification=previous - %w[moving still spatial volumes fossils]
  case key
  when 'volumes'; practice=%w[spatial moving]
  when 'mnemonical'; practice=(practice+['spatial']).uniq
  when 'fossils'; practice=['still']; classification |= ['mixed-media']
  when 'lightscapes','manifestations','ntsa'; practice=['still']; classification |= ['photography']
  end
  data['practice']=practice
  data['categories']=classification
  changes[path]=doc(data,body)
end
unless File.exist?('_projects/mnemonical.md')
  changes['_projects/mnemonical.md']=doc({'title'=>'Mnemonical','layout'=>'project','practice'=>['spatial'],'categories'=>[],'thumbnail'=>'/img/film_stills/mnemonical.png','order'=>20,'images'=>[],'current'=>false})
end
changes['work/index.html']=<<~'HTML'
---
title: Work
---
<section class="container py-4 work-landing">
  <h1>Work</h1>
  <div class="row g-3 row-cols-1 row-cols-md-3 practice-cards mt-3 mb-5">
    {% for practice in site.data.practices %}
      <div class="col">{% include category-card.html category=practice %}</div>
    {% endfor %}
  </div>
  {% assign selected = '' | split: ',' %}
  {% for slug in site.data.selected-work %}
    {% assign url = '/work/projects/' | append: slug | append: '/' %}
    {% assign match = site.projects | where: 'url', url %}
    {% assign selected = selected | concat: match %}
  {% endfor %}
  {% if selected.size > 0 %}
    <h2 class="mb-3">Selected Work</h2>
    {% include gallery.html items=selected %}
  {% endif %}
</section>
HTML
changes['_includes/work-nav.html']=<<~'HTML'
<nav class="work-nav practice-nav" aria-label="Artistic practices">
  {% for practice in site.data.practices %}
    {% assign url = '/work/' | append: practice.key | append: '/' %}
    <a href="{{ url | relative_url }}"{% if page.practice == practice.key %} class="active"{% if page.category == nil %} aria-current="page"{% endif %}{% endif %}>{{ practice.title | escape }}</a>
  {% endfor %}
</nav>
{% assign classifications = site.data.categories | where_exp: 'c', 'c.practices contains page.practice' %}
<nav class="work-nav classification-nav" aria-label="Work classifications">
  {% assign all_url = '/work/' | append: page.practice | append: '/' %}
  <a href="{{ all_url | relative_url }}"{% unless page.category %} class="active" aria-current="page"{% endunless %}>All</a>
  {% for category in classifications %}
    {% assign url = '/work/' | append: category.key | append: '/' %}
    <a href="{{ url | relative_url }}"{% if page.category == category.key %} class="active" aria-current="page"{% endif %}>{{ category.title | escape }}</a>
  {% endfor %}
</nav>
HTML
changes['_layouts/collection.html']=<<~'HTML'
---
layout: default
---
<section class="container py-4 practice-page">
  <h1>{{ page.title | escape }}</h1>
  {% include work-nav.html %}
  {{ content }}
  {% assign items = site.projects | where_exp: 'p', 'p.practice contains page.practice' %}
  {% if page.category %}
    {% assign items = items | where_exp: 'p', 'p.categories contains page.category' %}
  {% endif %}
  {% assign items = items | sort: 'order' %}
  {% if items.size > 0 %}
    {% include gallery.html items=items %}
  {% else %}
    <p class="text-muted py-4">Works forthcoming.</p>
  {% endif %}
</section>
HTML
(practices+cats).each do |entry|
  key=entry['key']; path="work/#{key}/index.html"
  data={'layout'=>'collection','title'=>entry['title'],'practice'=>entry['practices'] ? entry['practices'].first : key}
  data['category']=key if entry['practices']
  body=File.exist?(path) ? split_doc(path)[1] : ''
  changes[path]=doc(data,body)
end
%w[volumes fossils].each do |key|
  changes["work/#{key}/index.html"]=doc({'title'=>key.capitalize},"<p class=\"container py-4\"><a href=\"{{ '/work/projects/#{key}/' | relative_url }}\">View #{key.capitalize}</a></p>\n<script>location.replace({{ '/work/projects/#{key}/' | relative_url | jsonify }});</script>\n")
end
changes['_includes/project-taxonomy.html']=<<~'HTML'
<div class="project-categories">
  {% for key in page.practice %}
    {% assign entry = site.data.practices | where: 'key', key | first %}
    {% if entry %}<a href="{{ '/work/' | append: key | append: '/' | relative_url }}">{{ entry.title | escape }}</a>{% endif %}
  {% endfor %}
  {% for key in page.categories %}
    {% assign entry = site.data.categories | where: 'key', key | first %}
    {% if entry %}<a href="{{ '/work/' | append: key | append: '/' | relative_url }}">{{ entry.title | escape }}</a>{% endif %}
  {% endfor %}
</div>
HTML
path='_layouts/project.html'; text=File.read(path)
unless text.include?('include project-taxonomy.html')
  pattern=/<div class="project-categories">.*?<\/div>/m
  abort 'Project category block not found' unless text.match?(pattern)
  changes[path]=text.sub(pattern,'{% include project-taxonomy.html %}')
end
css=File.read('css/style.css')
marker='/* Practice navigation upgrade */'
unless css.include?(marker)
  changes['css/style.css']=css+"\n#{marker}\n"+<<~CSS
  .practice-cards .category-cover { aspect-ratio: 4 / 3; }
  .practice-cards .category-title { font-size: 1.25rem; }
  .practice-nav { margin: 1rem 0 .5rem; font-size: 1.05rem; }
  .classification-nav { margin: 0 0 2rem; font-size: .9rem; }
  .practice-nav a.active, .classification-nav a.active { color: #171717; text-decoration: underline; }
  CSS
end
%w[film photographic-series individual-artwork mixed-media current-project project].each do |name|
  path="_templates/#{name}.md"; next unless File.exist?(path)
  data,body=split_doc(path); next if data.key?('practice')
  data['practice']=[]; data['categories']=Array(data['categories'])-%w[moving still spatial volumes fossils]
  changes[path]=doc(data,body)
end
if File.exist?('README.md')
  readme=File.read('README.md'); heading='## Practice and classification navigation'
  unless readme.include?(heading)
    changes['README.md']=readme+"\n\n#{heading}\n\nThe Work page uses `_data/practices.yml` for Moving, Still and Spatial covers and `_data/selected-work.yml` for ordered project slugs. Projects use `practice: [moving]` (multiple values allowed) and `categories: [experimental]` for classifications. `_data/categories.yml` defines the practice associated with each classification. Add a collection page with matching `practice` and `category` front matter for new classifications. Older category documentation above is superseded by this section. Project URLs remain unchanged.\n"
  end
end
changes.each do |path,content|
  if File.exist?(path)
    dest=File.join(backup,path); FileUtils.mkdir_p(File.dirname(dest)); FileUtils.cp(path,dest)
  end
  FileUtils.mkdir_p(File.dirname(path)); File.write(path,content)
end
puts "Updated #{changes.size} files. Backups: #{backup}"
puts 'Review git diff and run bundle exec jekyll build --trace.'
