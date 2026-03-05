#!/usr/bin/env python3
"""
Pin Assignment Editor — MiniSRC Project
Reads a CSV file of signal→pin mappings and generates Quartus TCL
set_location_assignment commands for the .qsf project file.

Usage:
    python pin_assignment_editor.py <input.csv> [-o output.tcl]
"""

import csv
import sys
import argparse
from pathlib import Path


def parse_pin_csv(csv_path: Path) -> list[tuple[str, str]]:
    """Parse signal_name,pin_location CSV, skipping comments and blanks."""
    assignments = []
    with open(csv_path, 'r') as f:
        for line in f:
            stripped = line.strip()
            if not stripped or stripped.startswith('#'):
                continue
            parts = stripped.split(',')
            if len(parts) >= 2:
                signal = parts[0].strip()
                pin = parts[1].strip()
                if signal and pin:
                    assignments.append((signal, pin))
    return assignments


def generate_tcl(assignments: list[tuple[str, str]]) -> str:
    """Generate Quartus TCL pin assignment commands."""
    lines = [
        '# Auto-generated pin assignments',
        f'# Total: {len(assignments)} pins',
        ''
    ]
    for signal, pin in assignments:
        lines.append(f'set_location_assignment {pin} -to {signal}')
    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(
        description='Convert CSV pin assignments to Quartus TCL format'
    )
    parser.add_argument('input', help='Input CSV file (signal,pin)')
    parser.add_argument('-o', '--output', default=None,
                        help='Output TCL file (default: stdout)')
    args = parser.parse_args()

    csv_path = Path(args.input)
    if not csv_path.exists():
        print(f"Error: {csv_path} not found", file=sys.stderr)
        sys.exit(1)

    assignments = parse_pin_csv(csv_path)
    tcl_output = generate_tcl(assignments)

    if args.output:
        out_path = Path(args.output)
        out_path.write_text(tcl_output)
        print(f"Wrote {len(assignments)} assignments to {out_path}")
    else:
        print(tcl_output)


if __name__ == '__main__':
    main()