"""Independent numeric checks for synthetic contamination evidence, not experiments.
Run python validation/diagnostic_checks.py; uses only the Python standard library.
"""
from pathlib import Path
import json,math,csv
HERE=Path(__file__).resolve().parent

def run():
    data=json.loads((HERE.parent/'data/case.json').read_text())
    records={row[0]:(float(row[1]),float(row[2])) for row in data['diagnostic_measurements']['rows']}
    rows=[]
    def record(name,actual,expected,unit,tolerance=1e-7):
        error=abs(actual-expected);assert error<tolerance,(name,actual,expected)
        rows.append(dict(test=name,independent=actual,expected=expected,absolute_error=error,unit=unit,tolerance=tolerance))
    def difference(first,second):
        a,ua=records[first];b,ub=records[second]
        # Four equally weighted independent ±u perturbations have exact variance
        # u_a²+u_b², without importing the native quadrature implementation.
        realizations=[(a+sa*ua)-(b+sb*ub) for sa in [-1,1] for sb in [-1,1]]
        mean=sum(realizations)/4
        standard=math.sqrt(sum((v-mean)**2 for v in realizations)/4)
        return mean,standard
    c,uc=difference('C suspect, first low-dose scan','C reference film')
    dose,udose=difference('C suspect, later repeat','C suspect, first low-dose scan')
    oxygen,uo=difference('O suspect film','O reference film')
    record('Unexpected carbon line-response excess',c,.5653,'normalized response')
    record('Independent standard u of C excess',uc,math.sqrt(2)*.01,'normalized response')
    record('C excess in combined standard-u units',c/uc,.5653/(math.sqrt(2)*.01),'dimensionless')
    record('Short-repeat change in standard-u units',dose/udose,.0067/(math.sqrt(2)*.01),'dimensionless')
    record('O difference in standard-u units',oxygen/uo,.01/(math.sqrt(2)*.02),'dimensionless')
    record('Pre-treatment C model versus rounded review value',.7*(-math.expm1(-2.4/1.2)),records['C suspect, first low-dose scan'][0],'normalized response',.00005)
    record('Post-treatment C model versus rounded review value',.2*(-math.expm1(-1.2/1.2)),records['C suspect, after treatment'][0],'normalized response',.00005)
    assert c>3*uc and abs(dose)<3*udose and abs(oxygen)<3*uo
    (HERE/'diagnostic_benchmarks.json').write_text(json.dumps(rows,indent=2)+'\n')
    with (HERE/'diagnostic_results.csv').open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
    print(f'{len(rows)} diagnostic mathematical checks passed; all case observations are synthetic.')
if __name__=='__main__':run()
