"""Conda integration that loads the slow Xonsh hook from conda on the first `conda` call.

Until then, condabin/ is on PATH, so `mamba` and the other binaries work.
`mamba activate` fails. Use `conda activate`. In mamba 2.x, the Xonsh hook
adds completers and nothing else, and a subprocess cannot change the environment of the parent shell.
"""

import os
import subprocess
import sys


def _find_conda_root():
    candidates = []
    if sys.platform == 'darwin':
        candidates += [
            '/opt/homebrew/Caskroom/miniforge/base',
            '/opt/homebrew/Caskroom/miniconda/base',
            '/usr/local/Caskroom/miniforge/base',
            '/usr/local/Caskroom/miniconda/base',
        ]
    candidates += [os.path.expanduser(f'~/{name}') for name in ('miniforge3', 'miniconda3', 'anaconda3')]
    if sys.platform != 'win32':
        candidates += ['/opt/miniforge3', '/opt/miniconda3', '/opt/conda']
    for root in candidates:
        if os.path.isdir(os.path.join(root, 'condabin')):
            return root
    return None


def _conda_integration(root):
    # This file deletes its helper names, and the alias and the completer keep their values in this closure
    conda = os.path.join(root, 'condabin', 'conda.bat' if sys.platform == 'win32' else 'conda')
    envs_dir = os.path.join(root, 'envs')
    commands = {
        'activate', 'deactivate', 'install', 'remove', 'uninstall', 'update', 'upgrade',
        'list', 'search', 'info', 'clean', 'config', 'create', 'env', 'run', 'init',
        '-h', '--help', '-V', '--version',
    }

    # The hook has its own completer, but it imports conda, which is not in the Xonsh environment
    def complete(prefix, line, start, end, ctx):
        args = line.split(' ')
        if args[0] != 'conda':
            return None
        possible = set()
        if len(args) == 2:
            possible = commands
        elif len(args) == 3 and args[1] == 'env':
            possible = {'list', 'create', 'remove', 'export', 'update'}
        elif len(args) == 3 and args[1] == 'activate' and os.path.isdir(envs_dir):
            possible = {d.name for d in os.scandir(envs_dir) if d.is_dir()}
        return {p for p in possible if p.startswith(prefix)}

    def register_completer():
        __xonsh__.completers['conda'] = complete
        __xonsh__.completers.move_to_end('conda', last=False)

    def load_hook(args):
        del aliases['conda']
        hook = subprocess.run([conda, 'shell.xonsh', 'hook'], capture_output=True, text=True).stdout
        lines = hook.rstrip().splitlines()
        # The hook ends with conda activate when `auto_activate_base` is on, and that fails inside an alias
        if lines and lines[-1].lstrip().startswith('conda activate'):
            lines.pop()
        execx('\n'.join(lines))
        register_completer()
        # conda is now the alias from the hook, or the `condabin` executable when the hook did not define the alias
        return ![conda @(args)].returncode

    return register_completer, load_hook


_conda_root = _find_conda_root()
if _conda_root is not None:
    $PATH.add(os.path.join(_conda_root, 'condabin'))
    _register_completer, aliases['conda'] = _conda_integration(_conda_root)
    _register_completer()
    del _register_completer
del _conda_root, _find_conda_root, _conda_integration
