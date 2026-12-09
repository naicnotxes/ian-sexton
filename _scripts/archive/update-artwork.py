from pathlib import Path
import re
root=Path.cwd()
if not (root/'_config.yml').exists() or not (root/'_projects').is_dir():
    raise SystemExit('Run from the Jekyll repository root.')
films={'across-the-pond':'across_the_pond.jpg','ten-skies-impatience':'ten_skies_impatience.png','phase-shift':'phase_shift.jpg','thinly-veiled-threats':'thinly_veiled_threats.png','spectrum-analysis':'spectrum_analysis.png','wetlands':'wetlands.png','crow-encode-error':'crow_encode_error.png','fragmentation':'fragmentation.jpg','frequency-response':'frequency_response.jpg','mechanistics':'mechanistics.png','katherine':'katherine.jpg','wonderland':'wonderland.png','the-inheritance':'the_inheritance.jpg'}
for slug,name in films.items():
    p=root/'_projects'/f'{slug}.md'
    if not p.exists():
        print('Missing project:',p); continue
    if not (root/'img/film_stills'/name).is_file():
        print('Missing image:',name); continue
    s=p.read_text(); parts=s.split('---',2)
    if len(parts)!=3 or parts[0].strip():
        print('Invalid front matter:',p); continue
    field='thumbnail: /img/film_stills/'+name
    if re.search(r'^thumbnail:[^\n]*',parts[1],re.M): parts[1]=re.sub(r'^thumbnail:[^\n]*',field,parts[1],count=1,flags=re.M)
    else: parts[1]=parts[1].rstrip()+'\n'+field+'\n'
    p.write_text('---'.join(parts)); print('Updated',p)
series=[('collage','Collage',None),('lightscapes','Lightscapes','lightscape-045.jpg'),('manifestations','Manifestations','007_7.JPG'),('ntsa','NTSA','2_post-industrial_service_economics.jpg'),('volumes','Volumes','thesis-6.jpg')]
def natural(p): return [int(x) if x.isdigit() else x.lower() for x in re.split(r'(\d+)',p.name)]
import json
for i,(slug,title,cover) in enumerate(series,1):
    p=root/'_projects'/f'{slug}.md'
    if p.exists(): print('Preserved existing',p); continue
    images=sorted((root/'img'/slug).glob('*'),key=natural)
    images=[x for x in images if x.is_file() and x.suffix.lower() in ('.jpg','.jpeg','.png','.webp')]
    if not images: print('No images:',slug); continue
    cover=cover or images[0].name
    if not (root/'img'/slug/cover).is_file(): cover=images[0].name
    q=json.dumps
    lines=['---','title: '+q(title),'layout: project','categories:','  - still']+(['  - volumes'] if slug=='volumes' else [])+['medium:','year:','order: '+str(i*10),'thumbnail: '+q('/img/'+slug+'/'+cover),'gallery_mode: sequential','featured: false','current: false','images:']
    for x in images: lines+=['  - src: '+q('/'+x.relative_to(root).as_posix()),'    title:','    caption:','    alt:']
    p.write_text('\n'.join(lines+['---',''])); print('Created',p)
