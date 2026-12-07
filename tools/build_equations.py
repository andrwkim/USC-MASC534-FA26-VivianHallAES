"""Optional developer tool: rebuild bundled math images with Matplotlib.
Players do NOT need Python, Matplotlib, a network connection or a TeX install.
The PNGs ship with the Godot project; data/equations.json retains editable math.
"""
from pathlib import Path
import json
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

root=Path(__file__).resolve().parents[1]
equations=json.loads((root/'data/equations.json').read_text())
plt.rcParams.update({'mathtext.fontset':'dejavusans','font.family':'DejaVu Sans'})
for name,item in equations.items():
    # A common canvas keeps type size and vertical spacing consistent. The
    # in-game image fits the reading column, retaining its aspect ratio.
    fig=plt.figure(figsize=(8,1.15),dpi=180)
    fig.patch.set_alpha(0)
    artist=fig.text(0.5,0.5,'$'+item['latex']+'$',ha='center',va='center',fontsize=23,color='#213d4b')
    fig.canvas.draw()
    bounds=artist.get_window_extent(fig.canvas.get_renderer())
    if bounds.width>fig.bbox.width-40 or bounds.height>fig.bbox.height-20:
        raise ValueError('Equation exceeds padded canvas: '+name)
    dest=root/item['asset'].removeprefix('res://')
    dest.parent.mkdir(parents=True,exist_ok=True)
    fig.savefig(dest,dpi=180,transparent=True)
    plt.close(fig)
print('Built',len(equations),'bundled equation images.')
