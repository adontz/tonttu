#!/bin/env python3

from jinja2 import Environment
from jinja2 import FileSystemLoader
from jinja2 import nodes
from jinja2 import StrictUndefined
from jinja2.ext import Extension
from markupsafe import Markup
from pprint import pprint
from sys import argv
from utility.config import load_config

config = load_config(argv[1])


class ScriptExtension(Extension):
    tags = {"script"}

    def parse(self, parser):
        lineno = next(parser.stream).lineno
        body = parser.parse_statements(("name:endscript",), drop_needle=True)

        return nodes.CallBlock(self.call_method("_process", []), [], [], body).set_lineno(lineno)

    def _process(self, caller):
        content = caller()
        trailing = "\n" if content.endswith("\n") else ""
        out = "\n".join(line.replace("$", "\\$").replace('"', '\\"') + "\\n\\" for line in content.splitlines()) + trailing

        return Markup(out) if isinstance(content, Markup) else out


pprint(config, sort_dicts=False)

environment = Environment(
    loader=FileSystemLoader("."),
    autoescape=False,
    undefined=StrictUndefined,
    trim_blocks=True,
    lstrip_blocks=True,
    keep_trailing_newline=True,
    extensions=[ScriptExtension, "jinja2.ext.debug"],
)


with open(argv[3], "w") as script_file:
    script_file.write(environment.get_template(argv[2]).render(config=config))
