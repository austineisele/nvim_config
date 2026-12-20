# Neovim and Tmux usage

## Important Neovim Keymaps
<u>Leader key</u>: <space>

### Lsp
- `K`: hover documentation
- `gd`: go to definition (picker)
- `gD`: go to declaration
- `gr`: references (picker); Leader `gr` lists them in the quickfix instead
- `gI`: go to implementation
- `gy`: go to type definition
- Leader `ca`: code actions
- Leader `rn`: rename the symbol under the cursor (across the project)
- Leader `ee`: show the diagnostic under the cursor in a float
- Leader `ss` / `sS`: symbols in the file / workspace
- Leader `sd` / `sD`: diagnostics in the workspace / buffer

### Telescope
Snacks is the main picker; Telescope only loads for this.
- `<C-p>`: find files

### Snacks
Plugin to control other plugins...
#### Navigation
- `<Leader><space>`: Smart Find Files. Quickly open files in dir
- `<Leader> ff`: Find Files
- `<Leader> fp`: Look at Projects. From there, you can open files
- `<Leader> fr`: Look at recent files to open
- `<Leader> fb`: See recent buffers
- `]]`: Jump to the next reference of the word under the cursor
- `[[`: Jump to the previous reference
- Leader `e`: File explorer
- Leader `fc`: Find a file in the Neovim config

#### History
- Leader `:`: See recent commmands
- Leader `n`: Look at recent notifications
- Leader `s"`: Look at the register
- Leader `sm`: See current marks

#### Grep stuff
- Leader `sb`: See the lines in the bufers
- Leader `sB`: See the buffer for grep 
- Leader `sw`: Grep on a word that you're cursor is on
- Leader `/` or Leader `sg`: Live grep across the project

#### Git Stuff
- Leader `fg`: Find git files
- Leader `gb`: See git branches. You can checkout from here.
- Leader `gl`: Git log.
- Leader `gL`: Git log line.
- Leader `gs`: Git status. Looks at what is, and is not, being tracked
- Leader `gd`: Git diff (hunks)
- Leader `gf`: Git log of the current file
- Leader `gS`: Git stash
- Leader `gB`: Open the file/selection in the browser (remote repo)
- Leader `gg`: Opens LazyGit

#### Toggles
- Leader `uh` inlay hints, `ud` diagnostics, `uw` wrap, `us` spelling, `ul` line numbers, `uL` relative numbers
- Leader `ug` indent guides, `uD` dim, `uT` treesitter highlighting, `ub` dark/light background, `uc` conceal
- Leader `un`: Dismiss all notifications


#### Cool Stuff
- Leader `cR`: Rename a file
- Leader `sk`: Look at the keymaps.
- Leader `uC`: Set the color scheme. Brings menu with all schemes that are loaded. 
- Leader `sC`: Lists all the commands available
- Leader `z`: Toggle Zen mode
- Leader `Z`: Zoom the current window
- Leader `bd`: Delete the buffer (keeps the window)
- Leader `su`: Undo history
- Leader `.`: Toggle the scratch buffer. To write notes that you might need. 
- `<Leader>si`: Find an emoji 🐳
### Neotree
Plugin for menus
- <F2> in normal mode reveals the dir tree left
- <F3> in normal mode reveals the toggles the tree
- <F4> in normal mode closes the tree
#### In Tree
- `/` filter the tree
- `a` add either a directory, or a file, depending on the level
- `d` deletes either a directory or a file, depeneding on the level
- `r` renames either a directory or a file, depeneding on the level
- `t` opens file in a new Tab
- `s` opens file in vertical split
- `S` opens file in horizontal split 

### Formatter
- `:Format` formats the buffer (csharpier for C#, prettier/stylua elsewhere)
- Leader `gf` is taken by Snacks "Git Log File", so it no longer formats

### Terminal
Terminals open PowerShell (pwsh, with your profile). `:!` commands still run through Git Bash, which starts ~4x faster.
- `<C-/>` Toggles Terminal (starts pwsh directly)
- Leader then 't' in normal mode toggles a horizontal terminal on the bottom of the window (~0.3 s slower to open: it starts pwsh through bash)
- `<Esc>` in a terminal goes to normal mode
- `<C-Left/Down/Up/Right>` move between windows (also from a terminal); active once Leader `t` has been used
 
### Debugging
- `<leader>B`: Set new breakpoint
- `<Leader> bp`: Toggle Breakpoint in normal mode
- `<Leader> cb`: Clear all breakpoints
- `<Leader> lp`: Set log point breakpoint
- `<F5>`: starts or continues a debugging
- `<F6>`: Step into 
- `<F7>`: Step over
- `<F8>`: Step back
- `<F9>`: Step out
- `<Leader> dc`: Run to cursor
- `<Leader> ?`: Evaluate variable with ui
- `<Leader> dx` stops debugging session
- `<Leader> dl`: Run the last debug configuration again
- `<Leader> dr`: Open the debug REPL
- `<Leader> dh` / `dp`: Hover / preview the value under the cursor
- `<Leader> df` / `ds`: Frames / scopes in a float
- C#: `<F5>` asks for the project, builds it and starts it (see C# / .NET)

### C# / .NET (easy-dotnet)
Replaces Rider. Loads when you open a `.cs`, `.razor`, `.cshtml`, `.csproj`, `.sln`/`.slnx` or `.props` file, and starts Roslyn (with Roslynator analyzers) after the file is on screen. Group prefix is Leader `D` (capital); which-key shows it as "Dotnet".
- Leader `Db`: Build project
- Leader `DB`: Build solution (errors to quickfix)
- Leader `Dr`: Run project
- Leader `DR`: Run with a launch profile
- Leader `Dw`: `dotnet watch`
- Leader `Dd`: Debug project (also `<F5>` in a C# file: pick the project, it builds and finds the DLL)
- Leader `Dt`: Open the test runner
- Leader `DT`: Run tests
- Leader `Dn`: New project/item from a template
- Leader `Da`: Add a NuGet package
- Leader `Do`: Outdated NuGet packages (in that window: Leader `pu` upgrade one, Leader `pa` upgrade all)
- Leader `Ds`: User secrets
- Leader `DS`: Select the solution
- Leader `De`: Solution-wide errors
- Leader `Dc`: Clean
- Leader `Du`: Restore
- Leader `Dx`: Toggle the build/run terminal
- Leader `D<space>`: Pick from every `:Dotnet` command

#### In the test runner
- `<Leader>r` run test, `<Leader>R` run all, `<Leader>d` debug test
- `<Leader>p` peek the stack trace of a failed test, `<Leader>g` go to the test's file
- `]f` / `[f` next / previous failing test
- `o` expand, `E` expand node, `W` collapse all, `<C-r>` refresh, `<C-c>` cancel, `q` close

#### In a C# test file
- `<Leader>r` run the test under the cursor, `<Leader>t` run all tests in the file, `<Leader>d` debug the test
- `<Leader>p` peek the stack trace, `<Leader>e` build errors
- These override the normal Leader `t` (toggle terminal) in those buffers only

#### In the build/run terminal
- `<Tab>` / `<S-Tab>` next / previous tab, `+` new terminal, `X` close tab, `q` hide

#### Other
- Empty `.cs` files created on disk (e.g. Neotree `a`) are filled with `namespace X;` and a class
- `:checkhealth easy-dotnet` checks the tools (`EasyDotnet` and `roslyn-language-server` global dotnet tools; install commands are at the top of `lua/plugins/easy-dotnet.lua`)

### Git hunks (gitsigns)
In files tracked by git:
- `]c` / `[c`: Next / previous changed hunk
- Leader `hs` / `hr`: Stage / reset the hunk (or the selected lines)
- Leader `hS` / `hR`: Stage / reset the whole buffer
- Leader `hu`: Undo the last stage
- Leader `hp`: Preview the hunk
- Leader `hb`: Blame the line
- Leader `hd` / `hD`: Diff against the index / the last commit
- Leader `tb`: Toggle blame on the current line
- Leader `td`: Toggle showing deleted lines
- `ih`: Hunk text object (e.g. `dih`, `vih`)


### Other
- Leader `y` / `Y`: Yank to the system clipboard
- Leader `cd`: Copy the current file's directory to the clipboard
- Leader `db`: Toggle the database UI (dadbod)
- Leader `v`: Markdown preview in the browser
- `<C-Space>`: Select the parent syntax node (repeat to grow); `<BS>` in visual mode shrinks

### Harpoon
- Leader "a" - Add a file to Harpoon
- Leader "H" - Toggle the Harpoon Menu
- Leader 1 through 5 - Move to a certain file

### Claude Code
Drives the `claude` CLI from inside Neovim (selection context, open-buffer awareness, in-editor diff review). Group prefix is Leader `C` (capital). which-key shows it as "Claude Code".
- Leader `Cc`: Toggle the Claude terminal (opens in a right split)
- Leader `Cf`: Focus the Claude window
- Leader `Cr`: Resume a past session
- Leader `CC`: Continue the last session
- Leader `Cb`: Add the current buffer to Claude's context
- Leader `Cs`: (visual mode) Send the selection to Claude
- Leader `Cs`: (in Neotree) Add the file/dir under the cursor
- Leader `Ca`: Accept a Claude-proposed diff
- Leader `Cd`: Deny a Claude-proposed diff

`Ca`/`Cd` only act while you're in a Claude-proposed diff buffer; they're inert otherwise.

### Shell Shortcuts (PowerShell profile)
- `rmain` Main erouters repo (`eroutersnextgen`)
- `rweb` SolidJs repo
- `sup` SupLib repo
- `flib` FormLib repo
- `fbl` fb-lib repo
- `spc` / `spcweb` SPCDashboard (opens the solution) / its web project
- `spec` spec-projs-api (opens the solution)
- Back-end runners (`rtvrunl`, `certsrunt`, ...): see the WezTerm README (`~/.config/wezterm/README.md`)


### Useful vim commands
- Rename a variable across a project. 
    - Do a live grep with telescope. To add it to the quickfix, do `<CR-q>`
    - Once quickfix is populated:
    `:cdo s/foo/bar` 
    - Add `g` for all occurances, not just first, and `c` to confirm all
- Macros: record keystrokes to register
    - `q{0-9a-zA-Z}`: starts a recording to the register
    - `q`: stops recording
    - `@{0-9a-zA-Z}`: Execute the contents of the register
    - `@@`: Repeat that repition N times
- Windows: A viewport on a Buffer (which is an in-memory text)
    - `CTRW-W h/j/k/l`: move between windows with standard vim motions
    - `CTRL-W q`: quits current window
    - `CTRL-W s`: Split the current window horizontally in two
    - `CTRL-W v`: Split the current window vertically in two
    - `CTRL-W n`: Split the window horizontally, with one a new file
    - `CTRL-W o`: Make the current window the only one on the screen. All others close
    - `CTRL-W W`: Move the cursor to the window to the above/left without count. Toggles
    - `CTRL-W t`: Move cursor to the top-left window
    - `CTRL-W b`: Move cursor to the bottom-right window
    - `CTRL-W H/J/K/L`: Move the windows themselves in the direction of the vim motions
    - `CTRL-W T`: Move the current window to a new tab page
    - Sizing Windows: When you do split, here is a way to resize them: 
        - `CTRL-W =`: make all windows the same size.
        - `CTRL-W -`: Reduce the size of the window
        - `CTRL-W +`: Increase the size of the window
        - `CTRL-W -{N}`: Reduce the size of the window by N count
        - `CTRL-W + {N}`: Increase the size of the window by N count
        - Can also use the mouse on the status bar
- Tabs: A collection of viewports
    - Use Neotree (`t`) to open file in new tab
    - `tabnew` <filename> for a new file in a new tab
    - `tabedit` <filename> for to edit a file in a tab
    - `gt` navigate to next tab
    - `gT` navigate to previous tab
    - `tabs` lists the tabs
    - `tabsclose` closes the current tab




