# clipwrite.vim

*Written with the assistance of Claude Opus 5.5*

**Copy unnamed buffer contents into the system clipboard on `:write`.**

Type `:w` in a buffer that has no name, and its whole contents go to the
system clipboard. You no longer get this error:

```
E32: No file name
```

This helps when you use Vim as a scratch pad: open Vim, write some text,
type `:w`, and paste the text into another program.

## Usage

In an unnamed buffer, use the `:write` command *without* a filename argument.
Any of these will trigger the plugin:

```vim
:w
:w!
:write!
:wri
```

If the system clipboard works, the plugin copies the buffer into the `"+`
register and says so:

```
clipwrite: 12 lines copied to the system clipboard
```

If the clipboard isn't available (for example, your Vim was built without
`+clipboard`, or no X display is reachable), you get a warning instead and
nothing is copied:

```
clipwrite: system clipboard ("+) is unavailable; buffer not copied
```

You can also run `:ClipWrite` yourself to copy the current buffer, whether it
has a name or not.



### What it leaves alone

The plugin is deliberately narrow. Everything below behaves exactly as in stock
Vim:

| Command                                                 | Behavior                                              |
| ------------------------------------------------------- | ----------------------------------------------------- |
| `:w filename`                                           | Writes the file and names the buffer, as usual        |
| `:w` in a buffer that has a name                        | Writes the file, as usual                             |
| `:%w`, `:1,5w`, and other ranges                        | `E32`                                                 |
| `:wq`, `:x`, `ZZ`                                       | `E32`                                                 |
| `:w` in special buffers (`'buftype'` set, e.g. plugins) | Unchanged                                             |

**The buffer stays modified.** Copying to the clipboard isn't a real save, so
`:q` still warns you about unsaved changes, just as it would after `E32`.



## How it works

You might expect a `BufWritePre` or `BufWriteCmd` autocommand to handle this.
It can't: when a buffer has no name, Vim raises `E32` before it fires any write
autocommand. Even `'buftype'` set to `acwrite` gives `E32`.

So the plugin acts before the command runs. It maps `<CR>` in command-line
mode with an `<expr>` mapping. When you press Enter, the mapping looks at the
command line. It swaps the command for `:ClipWrite` only if **all** of these
conditions are true:

- it's a `:` command line, not a search (`/`, `?`) or an `input()` prompt
- the line is just `w`, `write` (or any abbreviation of it), with an optional
  `!` and no argument or range
- the current buffer has no name
- `'buftype'` is empty, which means a normal buffer

Otherwise `<CR>` works as usual.

`:ClipWrite` checks `has('clipboard_working')`. Unlike `has('clipboard')`,
this is also false when Vim was built with clipboard support but can't reach a
clipboard at the moment, such as over SSH with no `$DISPLAY`. If the check
passes, the plugin puts the buffer into `"+` linewise with `setreg()`.

### Limitations

- **Only a `:w` you type is caught.** A mapping such as
  `nnoremap <Leader>w :w<CR>`, a `<Cmd>w<CR>` mapping, `:execute 'w'` and
  scripts don't pass through a mapped `<CR>`, so they still get `E32`. To get
  the same result from a mapping, call `:ClipWrite` in it.
- **`<CR>` in command-line mode is now mapped.** If another plugin also maps
  it, whichever loads last wins. Check with `:verbose cmap <CR>`.
- **The clipboard may not outlive Vim.** On X11, what you copied disappears when
  Vim exits unless a clipboard manager takes it over.

## Requirements

- Vim 8.1.1837 or later, built with `+clipboard` (check with
  `:echo has('clipboard_working')`, which should print `1`)
- Not written for Neovim

## Installation

clipwrite is a single file, `clipwrite.vim`, so install it the way you would
any other plugin.

### Plain `plugin/` directory

Copy or symlink the file into your plugin directory:

```sh
mkdir -p ~/.vim/plugin
cp clipwrite.vim ~/.vim/plugin/
```

### Vim 8 native packages

```sh
mkdir -p ~/.vim/pack/clipwrite/start/clipwrite/plugin
cp clipwrite.vim ~/.vim/pack/clipwrite/start/clipwrite/plugin/
```

### Plugin managers

vim-plug, Vundle and similar managers expect a repository with the file at
`plugin/clipwrite.vim`. Put it there in its own repository, then add it the
usual way:

```vim
Plug 'fadein/clipwrite.vim'
```

### Trying it without installing

```vim
:source /path/to/clipwrite.vim
```

## Disabling

To stop it loading, put this in your `vimrc`:

```vim
let g:loaded_clipwrite = 1
```

To turn it off for the current session, run `:cunmap <CR>`.


## License

This plugin is licensed under the same terms as Vim itself.

```vim
:help license
```
