"""Ctrl+click in kitty (mouse_map in kitty.conf). Over Neovim the click goes to Neovim, which jumps to the definition
(nvim/lua/config/keymaps.lua). Anywhere else it selects the word and runs kitty-open-clicked-word, as before.

kitty handles a mouse_map before the program sees the click and can't limit one to a program, hence this kitten.
"""
import os
import subprocess

from kittens.tui.handler import result_handler

OPEN_WORD = ('combine : mouse_selection word : launch --type=background --allow-remote-control --cwd=current '
             'kitty-open-clicked-word')


def tmux(*args):
    return subprocess.run(['tmux', *args], capture_output=True, text=True, timeout=1).stdout.splitlines()


def tmux_session(tty):
    """The tmux session shown in this terminal, or '' when it isn't running tmux."""
    for line in tmux('list-clients', '-F', '#{client_tty}\t#{session_id}'):
        client_tty, session = line.split('\t')
        if client_tty == tty:
            return session
    return ''


def tmux_command_at(session, x, y):
    """The program in the tmux pane at cell x, y of this session's current window."""
    fields = ('#{?#{&&:#{==:#{status-position},top},#{!=:#{status},off}},1,0}\t#{window_zoomed_flag}\t#{pane_active}\t'
              '#{pane_left}\t#{pane_right}\t#{pane_top}\t#{pane_bottom}\t#{pane_current_command}')
    for line in tmux('list-panes', '-t', session, '-F', fields):
        bar, zoomed, active, left, right, top, bottom, command = line.split('\t')
        if zoomed == '1' and active == '0':
            continue  # hidden behind the zoomed pane
        if int(left) <= x <= int(right) and int(top) <= y - int(bar) <= int(bottom):
            return command
    return ''


def over_nvim(window, x, y):
    # by terminal, not process: kitty reports no foreground process for a tmux client
    session = tmux_session(os.ptsname(window.child.child_fd))
    if session:
        return tmux_command_at(session, x, y) == 'nvim'
    return any(os.path.basename((p['cmdline'] or [''])[0]) == 'nvim' for p in window.child.foreground_processes)


def main(args):
    pass


@result_handler(no_ui=True)
def handle_result(args, answer, target_window_id, boss):
    window = boss.window_id_map.get(target_window_id)
    if window is None:
        return
    mouse = window.current_mouse_position()
    try:
        nvim = mouse is not None and over_nvim(window, mouse['cell_x'], mouse['cell_y'])
    except Exception:
        nvim = False
    if nvim:
        # an SGR mouse press: button 0 (left) + 16 (ctrl), at 1-based column;row
        window.write_to_child(f"\x1b[<16;{mouse['cell_x'] + 1};{mouse['cell_y'] + 1}M")
    else:
        boss.combine(OPEN_WORD, window_for_dispatch=window, dispatch_type='MouseEvent')
