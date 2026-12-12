# Website Development Commands

## Start development server

bundle exec jekyll serve --host 0.0.0.0 --port 4000

## Clean and restart

bundle exec jekyll clean
bundle exec jekyll serve --host 0.0.0.0 --port 4000

## Build static website

bundle exec jekyll build

## Check repository status

git status

## Commit changes

git add .
git commit -m "Update portfolio"

## Push changes to GitHub

git push origin main



# Activate image processing environment
source .venv/bin/activate

# Audit original images
python _scripts/optimize-images.py --audit

# Process new or modified images
python _scripts/optimize-images.py

# Force regeneration of all optimized images
python _scripts/optimize-images.py --force

# Check optimized image storage
du -h --max-depth=1 assets/images/
## Image optimization

Activate the Python environment:

source .venv/bin/activate

Audit original images:

python _scripts/optimize-images.py --audit

Generate optimized images:

python _scripts/optimize-images.py

Force regeneration:

python _scripts/optimize-images.py --force

Check production website size:

du -sh _site/
du -sh _site/assets/images/

Verify originals are excluded:

test ! -d _site/img && echo "Original images successfully excluded"

