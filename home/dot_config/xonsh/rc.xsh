r"""Xonsh rc, portable across macOS, Linux, and Windows.

Install / rebuild / add packages: see docs/tools.md in the repo.
"""

import os
import shutil
import subprocess
import sys

$XDG_CONFIG_HOME = ${...}.get('XDG_CONFIG_HOME', f'{$HOME}/.config')
# The managed configs stay in ~/.config even when XDG_CONFIG_HOME is custom
$STARSHIP_CONFIG = ${...}.get('STARSHIP_CONFIG', f'{$HOME}/.config/starship.toml')
$BAT_CONFIG_PATH = ${...}.get('BAT_CONFIG_PATH', f'{$HOME}/.config/bat/config')
# macOS tar adds ._ AppleDouble files to archives unless COPYFILE_DISABLE is set
$COPYFILE_DISABLE = ${...}.get('COPYFILE_DISABLE', '1')
# fzf fails on every call when this file is missing
if 'FZF_DEFAULT_OPTS_FILE' not in ${...} and os.path.isfile(f'{$HOME}/.config/fzf/fzfrc'):
    $FZF_DEFAULT_OPTS_FILE = f'{$HOME}/.config/fzf/fzfrc'

# local-env.sh is an untracked file for per-machine values, and xonsh reads the Bash version
if os.path.isfile(f'{$HOME}/.config/local-env.sh'):
    source-bash @(f'{$HOME}/.config/local-env.sh')

# Each add puts its entry first, and an entry that is already on PATH keeps its place
for _bin in ('/usr/local/bin', f'{$HOME}/bin', f'{$HOME}/.local/bin'):
    if os.path.isdir(_bin):
        $PATH.add(_bin, front=True)
del _bin

for _brew_prefix in ('/opt/homebrew', '/usr/local', '/home/linuxbrew/.linuxbrew'):
    if os.access(f'{_brew_prefix}/bin/brew', os.X_OK):
        $HOMEBREW_PREFIX = _brew_prefix
        $HOMEBREW_DOWNLOAD_CONCURRENCY = ${...}.get('HOMEBREW_DOWNLOAD_CONCURRENCY', 'auto')
        $PATH.add(f'{_brew_prefix}/sbin', front=True)
        $PATH.add(f'{_brew_prefix}/bin', front=True)
        break
del _brew_prefix

$XONSH_HISTORY_BACKEND = 'sqlite'
$ENABLE_ASYNC_PROMPT = True
$XONSH_COLOR_STYLE = 'catppuccin-mocha'
# PTK rounds the Catppuccin colors to 256 colors by default
$PROMPT_TOOLKIT_COLOR_DEPTH = 'DEPTH_24_BIT'

# The catppuccin-mocha style does not define these tokens
$XONSH_STYLE_OVERRIDES = {
    'Token.Name.Builtin': '#89b4fa noitalic',
    'Token.Error': '#f38ba8 bold',
    # xonsh builds the combined LS_COLORS tokens from these base tokens
    'Token.Color.BLACK':         '#45475a',
    'Token.Color.RED':           '#f38ba8',
    'Token.Color.GREEN':         '#a6e3a1',
    'Token.Color.YELLOW':        '#f9e2af',
    'Token.Color.BLUE':          '#89b4fa',
    'Token.Color.PURPLE':        '#cba6f7',
    'Token.Color.CYAN':          '#94e2d5',
    'Token.Color.WHITE':         '#cdd6f4',
    'Token.Color.BOLD_BLACK':    '#585b70 bold',
    'Token.Color.BOLD_RED':      '#f38ba8 bold',
    'Token.Color.BOLD_GREEN':    '#a6e3a1 bold',
    'Token.Color.BOLD_YELLOW':   '#f9e2af bold',
    'Token.Color.BOLD_BLUE':     '#89b4fa bold',
    'Token.Color.BOLD_PURPLE':   '#cba6f7 bold',
    'Token.Color.BOLD_CYAN':     '#89dceb bold',
    'Token.Color.BOLD_WHITE':    '#cdd6f4 bold',
    'Token.Color.BACKGROUND_BLACK':  'bg:#45475a',
    'Token.Color.BACKGROUND_RED':    'bg:#f38ba8',
    'Token.Color.BACKGROUND_GREEN':  'bg:#a6e3a1',
    'Token.Color.BACKGROUND_YELLOW': 'bg:#f9e2af',
    'Token.Color.BACKGROUND_BLUE':   'bg:#89b4fa',
    'Token.PTK.AutoSuggestion': '#6c7086',
    'Token.PTK.CompletionMenu': 'bg:#181825 #cdd6f4',
    'Token.PTK.CompletionMenu.Completion': 'bg:#181825 #cdd6f4',
    'Token.PTK.CompletionMenu.Completion.Current': 'bg:#89b4fa #11111b bold',
    'Token.PTK.Scrollbar.Background': 'bg:#181825',
    'Token.PTK.Scrollbar.Button': 'bg:#585b70',
}


def _source_init(tool, *args, start=None, rc=__file__):
    """Run the script that `tool *args` prints, from a cache file.

    Tool init commands are slow, and they print the same script each time.
    START caches the script from that text on, for a script whose first lines depend on the environment.
    Return whether the script from START ran.
    """
    from xonsh.codecache import run_script_with_cache

    binary = shutil.which(tool)
    if binary is None:
        return False
    cache_dir = os.path.join(${...}.get('XDG_CACHE_HOME', f'{$HOME}/.cache'), 'xonsh')
    cache = os.path.join(cache_dir, f'{tool}-init.xsh')
    real = os.path.realpath(binary)
    key = ' '.join(['#', real, str(os.stat(real).st_mtime_ns), str(os.stat(rc).st_mtime_ns), *args])
    try:
        with open(cache) as f:
            fresh = f.readline() == f'{key}\n'
    except OSError:
        fresh = False
    if not fresh:
        result = subprocess.run([binary, *args], capture_output=True, text=True,
                                env=__xonsh__.env.detype())
        script = result.stdout
        if result.returncode != 0 or not script.strip():
            return False
        if start is not None:
            index = script.find(start)
            # A script without START has a format that this function does not know
            if index < 0:
                execx(script)
                return False
            script = script[index:]
        temp = f'{cache}.{os.getpid()}'
        try:
            os.makedirs(cache_dir, exist_ok=True)
            with open(temp, 'w') as f:
                f.write(f'{key}\n{script}')
            # A shell that starts during the write must never read a partial cache
            os.replace(temp, cache)
        except OSError:
            if os.path.exists(temp):
                os.remove(temp)
            execx(script)
            return True
    # Unlike source, this keeps the compiled script in the xonsh script cache
    error = run_script_with_cache(cache, __xonsh__.execer, globals())[1]
    if error is not None:
        raise error
    return True


if $XONSH_INTERACTIVE:
    $AUTO_CD = True
    $UPDATE_OS_ENVIRON = True

    # These match how Fish searches and saves history
    $XONSH_HISTORY_MATCH_ANYWHERE = True
    $HISTCONTROL = 'ignoredups,ignorespace'
    if shutil.which('fish'):
        # Each completion starts fish, and the thread keeps typing responsive while it runs
        $COMPLETION_IN_THREAD = True
        # Without the xontrib, the bash completer stays in use
        xontrib load -s fish_completer

    # The style_name setter builds the LS_COLORS tokens from the theme before the overrides apply
    @events.on_post_init
    def _reapply_style_overrides(**kw):
        try:
            styler = __xonsh__.shell.shell.styler
        except AttributeError:
            return
        styler.override($XONSH_STYLE_OVERRIDES)
        for k in [k for k in list(styler.trap) if 'Color' in str(k)
                  and str(k) not in $XONSH_STYLE_OVERRIDES]:
            del styler.trap[k]
        styler.styles.maps[-1].colors.clear()
        from xonsh.pyghooks import color_token_by_name, file_color_tokens
        for code, xc in __xonsh__.env.get('LS_COLORS', {}).items():
            file_color_tokens[code] = color_token_by_name(xc, styler.styles)

    # mise can provide starship and zoxide
    # The lines before START set PATH for this environment, and mise_hook sets it again
    if _source_init('mise', 'activate', 'xonsh', start='from xonsh.built_ins import XSH\n\ndef _mise('):
        mise_hook()

    _starship = shutil.which('starship')
    if _starship is not None:
        import uuid

        $STARSHIP_SHELL = 'xonsh'
        $STARSHIP_SESSION_KEY = uuid.uuid4().hex

        # starship init runs starship twice per prompt with $(), which is slower and puts starship in the title
        # starship.toml has no right_format, so the right prompt stays empty
        def _starship_prompt(starship=_starship):
            last = __xonsh__.history[-1] if __xonsh__.history else None
            jobs = sum(1 for job in __xonsh__.all_jobs.values()
                       if job['obj'] and job['obj'].poll() is None)
            duration = round((last.ts[1] - last.ts[0]) * 1000) if last else 0
            return subprocess.run(
                [starship, 'prompt', f'--status={last.rtn if last else 0}',
                 f'--jobs={jobs}', f'--cmd-duration={duration}'],
                capture_output=True, text=True, env=__xonsh__.env.detype(),
            ).stdout

        $PROMPT = _starship_prompt
    del _starship

    if sys.platform == 'darwin' and os.path.isdir(f'{$HOME}/.orbstack/bin'):
        $PATH.add(f'{$HOME}/.orbstack/bin')

    _source_init('zoxide', 'init', 'xonsh', '--cmd', 'cd')

    if shutil.which('bat'):
        aliases['cat'] = ['bat', '--paging=never', '--style=plain', '--color=auto']

    if shutil.which('eza'):
        aliases['ls'] = ['eza', '--group-directories-first', '--icons=auto']
        aliases['ll'] = ['eza', '-l', '--group-directories-first', '--icons=auto']
        aliases['la'] = ['eza', '-a', '--group-directories-first', '--icons=auto']
        aliases['lt'] = ['eza', '-aT', '--group-directories-first', '--icons=auto']

del _source_init
