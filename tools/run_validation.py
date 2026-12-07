"""Reproduce all independent mathematical checks with Python's standard library.

Run from any working directory with python tools/run_validation.py.
The original numerical programs supply the reference comparisons. This runner
collects their outputs without importing the Godot equations.
"""

import csv
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
PROGRAMS = ("independent_checks.py", "scope_checks.py", "diagnostic_checks.py")
RESULTS = ("results.csv", "scope_results.csv", "diagnostic_results.csv")


def main():
    for program in PROGRAMS:
        subprocess.run(
            [sys.executable, str(ROOT / "validation" / program)],
            cwd=ROOT,
            check=True,
        )

    comparisons = []
    for filename in RESULTS:
        with (ROOT / "validation" / filename).open(newline="", encoding="utf-8") as source:
            for row in csv.DictReader(source):
                error = float(row["absolute_error"])
                tolerance = float(row["tolerance"])
                if error > tolerance:
                    raise ValueError(f'{row["test"]} exceeded its tolerance')
                comparisons.append({
                    "test": row["test"],
                    "expected": float(row.get("reference", row.get("expected"))),
                    "independent": float(row["independent"]),
                    "absolute_error": error,
                    "tolerance": tolerance,
                    "unit": row["unit"],
                    "source": "validation/" + filename,
                    "expected_display": f'{float(row.get("reference", row.get("expected"))):.8g}',
                    "independent_display": f'{float(row["independent"]):.8g}',
                    "error_display": f'{error:.3g}',
                    "tolerance_display": f'{tolerance:.3g}',
                })

    report = {
        "description": "Independent mathematical verification using synthetic inputs",
        "comparisons": len(comparisons),
        "passed": len(comparisons),
        "experimental_dataset_validated": False,
        "rows": comparisons,
    }
    (ROOT / "data" / "validation_summary.json").write_text(
        json.dumps(report, indent=2) + "\n", encoding="utf-8"
    )
    lines = [
        "# Reproduced quantitative checks",
        "",
        f"{len(comparisons)} of {len(comparisons)} comparisons meet their declared tolerances.",
        "",
        "Inputs are synthetic. Numerical agreement checks the implemented model.",
        "Experimental validation and material-specific calibration remain separate work.",
        "",
        "| Check | Expected | Independent calculation | Absolute error | Tolerance | Unit |",
        "|---|---:|---:|---:|---:|---|",
    ]
    for row in comparisons:
        lines.append(
            f'| {row["test"]} | {row["expected"]:.9g} | '
            f'{row["independent"]:.9g} | {row["absolute_error"]:.3g} | '
            f'{row["tolerance"]:.3g} | {row["unit"]} |'
        )
    (ROOT / "validation" / "SUMMARY.md").write_text(
        "\n".join(lines) + "\n", encoding="utf-8"
    )
    print(f'PASS: {len(comparisons)} comparisons. Wrote validation/SUMMARY.md '
          'and data/validation_summary.json.')


if __name__ == "__main__":
    main()
