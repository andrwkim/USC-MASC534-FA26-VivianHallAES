"""Independent checks for the scope edition; no Godot imports or third-party packages.
Run python validation/scope_checks.py. These verify synthetic mathematics, not experiment.
"""
from pathlib import Path
import math,json,csv
HERE=Path(__file__).resolve().parent

def poisson_variance(mu):
    p=math.exp(-mu);mass=p;m1=m2=0.0
    for k in range(1,2000):
        p*=mu/k;mass+=p;m1+=k*p;m2+=k*k*p
    return m2/mass-(m1/mass)**2

def rk4(path,n=10000):
    h=path/n;y=1.0
    for _ in range(n):
        k1=-y;k2=-(y+h*k1/2);k3=-(y+h*k2/2);k4=-(y+h*k3)
        y+=h*(k1+2*k2+2*k3+k4)/6
    return y

def run():
    rows=[]
    def compare(name,value,expected,unit):
        error=abs(value-expected)
        assert error<1e-7,(name,value,expected)
        rows.append(dict(test=name,independent=value,expected=expected,absolute_error=error,tolerance=1e-7,unit=unit))
    # Variance of independent signal+background and background-only observations.
    variance=poisson_variance(100)+poisson_variance(80)
    compare('Equal-dwell estimated-background SNR at 1s',20/math.sqrt(variance),20/math.sqrt(180),'dimensionless')
    # Search target dwell from enumerated count variance per second.
    lo,hi=0.0,30.0
    for _ in range(100):
        t=(lo+hi)/2
        if 20*math.sqrt(t)/math.sqrt(variance)<5:lo=t
        else:hi=t
    compare('Dwell in each acquisition for SNR5',(lo+hi)/2,11.25,'s')
    # Propagate a uniform-film attenuation through a twice-longer path by ODE.
    compare('Uniform same-EAL 60-degree prediction',rk4(2*math.log(2)),.25,'ratio')
    # Interpolate the two training observations without using the fitted g,b.
    predicted=512+(1524-512)*(1000-500)/(1500-500)
    compare('Independent calibration holdout display residual',1018.4-predicted,.4,'eV')
    compare('Uniform-model residual in declared standard-u units',(.35-rk4(2*math.log(2)))/.01,10,'dimensionless')
    (HERE/'scope_benchmarks.json').write_text(json.dumps(rows,indent=2)+'\n')
    with (HERE/'scope_results.csv').open('w',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=list(rows[0]));writer.writeheader();writer.writerows(rows)
    print(f'{len(rows)} independent scope comparisons passed.')
if __name__=='__main__':run()
