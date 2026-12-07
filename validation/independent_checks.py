"""Independent mathematical verification, using Python's standard library.

This script does NOT import the Godot implementation. It compares analytical
references with numerical quadrature, RK4 ODE integration, probability sums,
finite differences and explicit area averaging. It is not experimental validation.
Run from this folder or the project root: python validation/independent_checks.py
"""
from pathlib import Path
import csv,json,math
HERE=Path(__file__).resolve().parent

def simpson(fun,a,b,n=10000):
    h=(b-a)/n
    return h/3*(fun(a)+fun(b)+4*sum(fun(a+h*i) for i in range(1,n,2))+2*sum(fun(a+h*i) for i in range(2,n,2)))

def rk4_survival(path_over_length,n=10000):
    # Solve dy/dx=-y, y(0)=1, without evaluating exp(-path_over_length).
    h=path_over_length/n;y=1.0
    for _ in range(n):
        k1=-y;k2=-(y+h*k1/2);k3=-(y+h*k2/2);k4=-(y+h*k3)
        y+=h*(k1+2*k2+2*k3+k4)/6
    return y

def normal(x,sigma):return math.exp(-.5*(x/sigma)**2)/(sigma*math.sqrt(2*math.pi))

def poisson_moments(mu):
    p=math.exp(-mu);total=p;first=second=0.0
    for k in range(1,1000):
        p*=mu/k;total+=p;first+=k*p;second+=k*k*p
    mean=first/total
    return mean,second/total-mean*mean

def run():
    rows=[]
    def record(name,reference,numerical,unit,tolerance=1e-7):
        error=abs(reference-numerical)
        assert error<=tolerance,(name,reference,numerical,error)
        rows.append(dict(test=name,reference=reference,independent=numerical,absolute_error=error,unit=unit,tolerance=tolerance))
    record('Survival z=3.2 lambda=1.6 normal',math.exp(-2),rk4_survival(2),'fraction')
    record('Survival z=3.2 lambda=1.6 angle60',math.exp(-4),rk4_survival(4),'fraction')
    d95=-1.6*math.log(.05)
    record('Integrated depth contribution at D95',.95,simpson(lambda z:math.exp(-z/1.6)/1.6,0,d95),'fraction')
    sigma=35/(2*math.sqrt(2*math.log(2)))
    record('50nm stripe center 35nm FWHM',math.erf(25/(math.sqrt(2)*sigma)),simpson(lambda s:normal(s,sigma),-25,25),'fraction')
    # Variance of a convolution from independent numerical central moments.
    scale=2*math.sqrt(2*math.log(2));s1=3/scale;s2=2/scale
    v1=simpson(lambda x:x*x*normal(x,s1),-12*s1,12*s1)
    v2=simpson(lambda x:x*x*normal(x,s2),-12*s2,12*s2)
    record('Independent Gaussian total FWHM',math.sqrt(13),scale*math.sqrt(v1+v2),'eV')
    mean,variance=poisson_moments(100)
    record('Known-background SNR S20 B80',2,20/math.sqrt(variance),'dimensionless')
    record('Uniform film t=lambda',math.exp(-1),rk4_survival(1),'ratio')
    physical_cells=[rk4_survival(2.4/1.6)]*70+[1.0]*30
    record('Patchy film explicit 100-cell area average',.3+.7*math.exp(-1.5),sum(physical_cells)/100,'ratio')
    R,L=.5,1.6;eps=1e-5
    thickness=lambda r,l:-l*math.log(r)
    derivative_R=(thickness(R+eps,L)-thickness(R-eps,L))/(2*eps)
    derivative_L=(thickness(R,L+eps)-thickness(R,L-eps))/(2*eps)
    u=math.hypot(derivative_R*.02,derivative_L*.10)
    record('Uniform thickness standard uncertainty',math.hypot(L*.02/R,math.log(R)*.10),u,'nm')
    # Invert rounded independent observations rather than reusing fitted values.
    R0,R60=.8944733,.8446260
    z=(1-R60)/(1-R0)-1
    recovered_t=-1.6*math.log(z);recovered_f=(1-R0)/(1-z)
    record('Two-angle inverse recovered coverage',.2,recovered_f,'fraction',2e-6)
    record('Two-angle inverse recovered thickness',1.2,recovered_t,'nm',1e-5)
    with (HERE/'results.csv').open('w',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=list(rows[0]));writer.writeheader();writer.writerows(rows)
    (HERE/'benchmarks.json').write_text(json.dumps(rows,indent=2))
    print(f'{len(rows)} independent mathematical comparisons passed; results.csv and benchmarks.json written.')

if __name__=='__main__':run()
