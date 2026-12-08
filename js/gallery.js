document.querySelectorAll('[data-gallery]').forEach(g => {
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
