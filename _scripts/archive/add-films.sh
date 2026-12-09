#!/usr/bin/env bash
set -euo pipefail
if [[ ! -f _config.yml || ! -d _projects ]]; then
  echo 'Run this from the Jekyll repository root.' >&2
  exit 1
fi
add_film() {
  local slug="$1" title="$2" video="$3" ratio="$4" thumb="$5" order="$6"
  local file="_projects/$slug.md"
  if [[ -e "$file" ]]; then echo "Skipped existing $file"; return; fi
  (
    set -o noclobber
    cat > "$file" <<YAML
---
title: "$title"
layout: project
categories:
  - moving
medium: Moving Image
order: $order
thumbnail: $thumb
vimeo_embed: "https://player.vimeo.com/video/$video"
aspect_ratio: "$ratio"
featured: false
current: false
---
YAML
  )
  echo "Created $file"
}
add_film ten-skies-impatience 'Ten Skies - Impatience' '518849618?h=16f613f099&autopause=0&player_id=0&app_id=58479' '8/5' '' 20
add_film phase-shift 'Phase Shift' '203748717?autopause=0&player_id=0&app_id=58479' '16/9' '' 30
add_film thinly-veiled-threats 'Thinly Veiled Threats' '271917156?h=f8c067cc3b&autopause=0&player_id=0&app_id=58479' '16/9' '' 40
add_film spectrum-analysis 'Spectrum Analysis' '203744034?h=ffb32dfc2e&autopause=0&player_id=0&app_id=58479' '16/9' '' 50
add_film wetlands 'Wetlands' '455254539?h=321f7789c5&autopause=0&player_id=0&app_id=58479' '16/9' '' 60
add_film crow-encode-error 'Crow - Encode Error' '382914939?h=ab31fb2e41&autopause=0&player_id=0&app_id=58479' '16/9' '' 70
add_film fragmentation 'Fragmentation' '405206621?h=63c124d1db&autopause=0&player_id=0&app_id=58479' '16/9' '' 80
add_film frequency-response 'Frequency Response' '203740836?h=9076406579&autopause=0&player_id=0&app_id=58479' '16/9' '/img/film_stills/frequency_response_edited.jpg' 90
add_film mechanistics 'Mechanistics' '430995196?h=d23fc5e979&autopause=0&player_id=0&app_id=58479' '16/9' '' 100
add_film katherine 'Katherine - excerpt' '307621730?h=45f7ccbd0e&autopause=0&player_id=0&app_id=58479' '16/9' '/img/film_stills/katherine_edited.jpg' 110
add_film wonderland 'Wonderland' '769116809?autopause=0&player_id=0&app_id=58479' '21/9' '/img/film_stills/wonderland_edited.png' 120
