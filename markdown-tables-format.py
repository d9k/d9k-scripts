#!/usr/bin/env python3

import argparse
import os


def parse_row(row):
    return [c.strip() for c in row.strip().strip('|').split('|')]


def is_separator(cells):
    return bool(cells) and all(set(c) <= set('-: ') and c.strip('-: ') == '' for c in cells)


def format_table(lines, start):
    table_rows = []
    j = start
    while j < len(lines) and lines[j].lstrip().startswith('|'):
        table_rows.append(lines[j])
        j += 1

    if len(table_rows) < 2:
        return table_rows, j

    header = parse_row(table_rows[0])
    data_rows = []
    for r in table_rows[1:]:
        cells = parse_row(r)
        if is_separator(cells):
            continue
        data_rows.append(cells)

    col_count = len(header)
    widths = [len(header[k]) if k < len(header) else 0 for k in range(col_count)]
    for cells in data_rows:
        for k in range(min(len(cells), col_count)):
            widths[k] = max(widths[k], len(cells[k]))

    def fmt(cells):
        padded = list(cells) + [''] * (col_count - len(cells))
        return '| ' + ' | '.join(padded[k].ljust(widths[k]) for k in range(col_count)) + ' |'

    out = [fmt(header)]
    out.append('| ' + ' | '.join('-' * w for w in widths) + ' |')
    for cells in data_rows:
        out.append(fmt(cells))

    return out, j


def main():
    parser = argparse.ArgumentParser(description='Align markdown tables in FILE (in place).')
    parser.add_argument('file', help='Markdown file path')
    args = parser.parse_args()

    path = args.file
    if not os.path.isfile(path):
        raise SystemExit(f'File not found: {path}')

    with open(path, 'r', encoding='utf-8') as f:
        lines = f.read().splitlines()

    out = []
    i = 0
    while i < len(lines):
        if lines[i].lstrip().startswith('|'):
            new_rows, j = format_table(lines, i)
            out.extend(new_rows)
            i = j
        else:
            out.append(lines[i])
            i += 1

    with open(path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(out) + ('\n' if out else ''))


if __name__ == '__main__':
    main()
