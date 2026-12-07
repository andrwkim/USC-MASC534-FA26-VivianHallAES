"""Optional report-figure reproduction. Requires matplotlib only for figures.
The Godot game and independent_checks.py need neither matplotlib nor Python.
"""
from pathlib import Path
import math
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
HERE=Path(__file__).resolve().parents[1]/'docs'/'figures';HERE.mkdir(exist_ok=True)
plt.rcParams.update({'font.size':10,'axes.spines.top':False,'axes.spines.right':False})
def save(fig,name):
    fig.tight_layout();fig.savefig(HERE/(name+'.svg'));plt.close(fig)
x=[i*.02 for i in range(501)]
fig,ax=plt.subplots(figsize=(6.5,3.6))
for a in [0,60]:
 length=1.6*math.cos(math.radians(a));ax.plot(x,[math.exp(-z/length) for z in x],label=f'{a}° from normal')
ax.set(xlabel='Depth z (nm)',ylabel='No-inelastic-loss probability P(z)',ylim=(0,1.02));ax.legend();save(fig,'figure1_escape')
fig,ax=plt.subplots(figsize=(6.5,3.6));xx=[-100+i*.25 for i in range(801)]
for width in [20,35,50,85]:
 den=width/(2*math.sqrt(math.log(2)));yy=[.5*(math.erf((v+25)/den)-math.erf((v-25)/den)) for v in xx];ax.plot(xx,yy,label=f'FWHM {width} nm')
ax.axhline(.9,color='gray',linestyle='--',label='90% center criterion');ax.set(xlabel='Lateral position (nm)',ylabel='Normalized stripe response',ylim=(0,1.05));ax.legend(fontsize=8);save(fig,'figure2_probe')
ratio=lambda f,t,L,a:1-f+f*math.exp(-t/(L*math.cos(math.radians(a))))
r0=ratio(.7,2.4,1.6,0);du=-1.6*math.log(r0);angles=[i*.2 for i in range(301)]
fig,ax=plt.subplots(figsize=(6.5,3.6));ax.plot(angles,[ratio(.7,2.4,1.6,a) for a in angles],label='Patchy: f=0.70, t=2.40 nm');ax.plot(angles,[math.exp(-du/(1.6*math.cos(math.radians(a)))) for a in angles],label=f'Uniform: d={du:.4f} nm')
ax.set(xlabel='Emission angle from normal (degrees)',ylabel='Substrate ratio to matched reference',ylim=(0,1));ax.legend();save(fig,'figure3_models')
fig,ax=plt.subplots(figsize=(6.5,3.6));time=[i*.05 for i in range(401)];ax.plot(time,[20*t/math.sqrt(100*t) if t else 0 for t in time],label='rs=20/s, known rb=80/s');ax.axhline(5,color='gray',linestyle='--');ax.plot([6.25],[5],'o',label='5-SNR threshold: 6.25 s');ax.set(xlabel='Dwell time (s)',ylabel='SNR (known-background model)');ax.legend();save(fig,'figure4_counting')
print('Four original, reproducible scientific SVG figures written.')
