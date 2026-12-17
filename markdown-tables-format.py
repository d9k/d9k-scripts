#!/usr/bin/env python3

import argparse
import difflib
import os
import sys
from datetime import datetime


def parse_row(row):
    return [c.strip() for c in row.strip().strip('|').split('|')]


def is_separator(cells):
    return bool(cells) and all(set(c) <= set('-: ') and c.strip('-: ') == '' for c in cells)


def format_lines(lines):
    out = []
    i = 0
    while i < len(lines):
        line = lines[i]
        if line.lstrip().startswith('|'):
            table_rows = []
            j = i
            while j < len(lines) and lines[j].lstrip().startswith('|'):
                table_rows.append(lines[j])
                j += 1

            if len(table_rows) < 2:
                out.extend(table_rows)
                i = j
                continue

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

            out.append(fmt(header))
            out.append('| ' + ' | '.join('-' * w for w in widths) + ' |')
            for cells in data_rows:
                out.append(fmt(cells))
            i = j
        else:
            out.append(line)
            i += 1
    return out


def ask_continue(action_name):
    prompt = f'(Press "y" to {action_name}): '
    sys.stdout.write(prompt)
    sys.stdout.flush()

    if not sys.stdin.isatty():
        input_char = sys.stdin.read(1)
    else:
        import termios
        import tty

        try:
            fd = sys.stdin.fileno()
            old_settings = termios.tcgetattr(fd)
            try:
                tty.setraw(fd)
                input_char = sys.stdin.read(1)
                sys.stdout.write(input_char)
                sys.stdout.flush()
            finally:
                termios.tcsetattr(fd, termios.TCSADRAIN, old_settings)
        except (KeyboardInterrupt, EOFError, termios.error, OSError):
            print()
            sys.exit(1)
    print()
    if input_char not in ('Y', 'y', 'д', 'Д'):
        return False
    return True


def main():
    parser = argparse.ArgumentParser(description='Align markdown tables in FILE (in place, with confirmation).')
    parser.add_argument('file', help='Markdown file path')
    args = parser.parse_args()

    path = args.file
    if not os.path.isfile(path):
        print(f'File not found: {path}', file=sys.stderr)
        sys.exit(2)

    basename = os.path.basename(path)
    stem = os.path.splitext(basename)[0]
    timestamp = datetime.now().strftime('%Y-%m-%d_%H-%M-%S')
    tmp_dir = '/tmp/markdown-tables-format'
    tmp_file = os.path.join(tmp_dir, f'{stem}_{timestamp}.md')

    with open(path, 'r', encoding='utf-8') as f:
        lines = f.read().splitlines()

    formatted = format_lines(lines)

    os.makedirs(tmp_dir, exist_ok=True)
    with open(tmp_file, 'w', encoding='utf-8') as f:
        f.write('\n'.join(formatted) + ('\n' if formatted else ''))

    print(f'Formatted copy written to: {tmp_file}')
    with open(tmp_file, 'r', encoding='utf-8') as f:
        formatted_content = f.read()
    with open(path, 'r', encoding='utf-8') as f:
        original_content = f.read()
    diff = difflib.unified_diff(
        original_content.splitlines(keepends=True),
        formatted_content.splitlines(keepends=True),
        fromfile=path,
        tofile=tmp_file,
        lineterm='\n'
    )
    diff_text = ''.join(diff)
    if diff_text:
        RED = '\033[31m'
        GREEN = '\033[32m'
        RESET = '\033[0m'
        for line in diff_text.splitlines(keepends=True):
            if line.startswith('+++') or line.startswith('---'):
                print(line, end='')
            elif line.startswith('+'):
                print(GREEN + line + RESET, end='')
            elif line.startswith('-'):
                print(RED + line + RESET, end='')
            else:
                print(line, end='')
    else:
        print('(no changes)')

    if not ask_continue('apply changes to original file'):
        print('Aborted')
        sys.exit(1)

    with open(tmp_file, 'r', encoding='utf-8') as f:
        content = f.read()
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)

    print(f'Applied to {path}')


if __name__ == '__main__':
    main()
