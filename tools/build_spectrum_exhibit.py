"""Rebuild the Floor 5 wall print from the two synthetic runs (developer tool)."""
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np

def main():
    fig, axes = plt.subplots(2, 1, figsize=(10, 6), sharex=True)
    ink, paper = "#13333e", "#faf5e8"
    fig.patch.set_facecolor(paper)
    fig.subplots_adjust(left=.105, right=.965, top=.78, bottom=.20, hspace=.27)
    fig.text(.075,.895,"Two beam energies, one specimen",fontsize=23,weight="bold",color=ink)
    fig.text(.078,.83,"Instrument run log    /    VH–Cu–17    /    Synthetic derivative spectra",fontsize=12,color=ink)
    display = np.linspace(200,2400,6601)
    energy = (display-6.0)/1.012
    for ax, beam, color in zip(axes,[3000,3500],["#176b73","#a8472e"]):
        signal = np.zeros_like(energy)
        for center, height in [(272,.55),(510,.38),(776,.18),(840,.30),(920,.8),(beam-1200,.45)]:
            z = (energy-(center-4))/4
            signal -= height*z*np.exp((1-z*z)/2)
        ax.set_facecolor(paper)
        ax.axhline(0,color="#bbc8c3",lw=.8)
        ax.plot(display,signal,color=color,lw=1.8)
        ax.text(.99,.83,f"{beam:,} eV primary beam",transform=ax.transAxes,ha="right",weight="bold",color=color,fontsize=12)
        ax.spines[["right","top"]].set_visible(False)
        ax.set(ylim=(-1,1),xlim=(200,2400),yticks=[-.8,0,.8])
        ax.tick_params(labelsize=10,colors=ink)
    fig.text(.028,.52,"dN/dE (a.u.)",rotation=90,va="center",color=ink,fontsize=12)
    axes[-1].set_xticks([200,600,1000,1400,1800,2200])
    axes[-1].set_xlabel("Displayed analyzer energy (eV)",fontsize=13,color=ink)
    fig.text(.078,.040,"Compare the negative minima. Which stay in place when the beam energy changes?",fontsize=12,color=ink)
    output = Path(__file__).resolve().parents[1]/"assets/exhibits/two_beam_runs.png"
    fig.savefig(output,dpi=150)
    plt.close(fig)

if __name__ == "__main__":
    main()
