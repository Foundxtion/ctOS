import argparse
import os
from pathlib import Path
import stat
import subprocess
import sys
import tempfile
import warnings

from tree_sitter import Language, Parser
import tree_sitter_nix


INDENT_WIDTH = 2


def use_tab_indentation(source, parser):
    root = parser.parse(source).root_node
    if root.has_error:
        raise ValueError("could not identify Nix string and comment boundaries")

    # Leading spaces in multiline strings can affect the evaluated value.
    protected_rows = set()
    nodes = [root]
    while nodes:
        node = nodes.pop()
        if node.type in {"string_expression", "indented_string_expression", "comment"}:
            protected_rows.update(range(node.start_point.row + 1, node.end_point.row + 1))
        else:
            nodes.extend(node.named_children)

    lines = source.split(b"\n")
    formatting = True
    for row, line in enumerate(lines):
        if row in protected_rows:
            continue

        if line.strip() == b"/*nixfmt:enable*/":
            formatting = True
        if formatting:
            indent = len(line) - len(line.lstrip(b" "))
            tabs = indent // INDENT_WIDTH
            lines[row] = b"\t" * tabs + line[tabs * INDENT_WIDTH :]
        if line.strip() == b"/*nixfmt:disable*/":
            formatting = False

    return b"\n".join(lines)


def main():
    args = argparse.ArgumentParser(description="Format repository Nix files with tabs.")
    args.add_argument("--check", action="store_true", help="Report files that need formatting.")
    check = args.parse_args().check

    # The Nixpkgs grammar binding returns its language pointer as an integer.
    with warnings.catch_warnings():
        warnings.filterwarnings("ignore", "int argument support is deprecated", DeprecationWarning)
        parser = Parser(Language(tree_sitter_nix.language()))

    paths = subprocess.check_output(
        ["git", "ls-files", "-z", "-co", "--exclude-standard", "--deduplicate", "--", "*.nix"]
    )
    failed = False
    for name in paths.split(b"\0"):
        if not name:
            continue
        path = Path(os.fsdecode(name))
        if path.is_symlink() or not path.is_file():
            continue

        original = path.read_bytes()
        try:
            formatted = subprocess.check_output(
                ["nixfmt", f"--indent={INDENT_WIDTH}", f"--filename={path}"], input=original
            )
            formatted = use_tab_indentation(formatted, parser)
        except subprocess.CalledProcessError:
            failed = True
            continue
        except ValueError as error:
            print(f"{path}: {error}", file=sys.stderr)
            failed = True
            continue

        if original == formatted:
            continue
        if check:
            print(f"{path}: run make nixfmt", file=sys.stderr)
            failed = True
        else:
            with tempfile.TemporaryDirectory(dir=path.parent) as directory:
                output = Path(directory) / "formatted"
                output.write_bytes(formatted)
                output.chmod(stat.S_IMODE(path.stat().st_mode))
                output.replace(path)

    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
