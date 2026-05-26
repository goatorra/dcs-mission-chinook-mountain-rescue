# MizFlow

DCS mission dynamic script injection and distribution tool.

**MizFlow** is a command-line tool for enhancing the development experience of highly scripted [DCS World](https://www.digitalcombatsimulator.com/) missions.

Develop your Lua scripts outside the DCS Mission Editor, in a well-organized workspace.  
Work comfortably using your preferred editor and version control system.  
Inject your scripts into the mission seamlessly as you develop.  
When you're ready to share, package a clean `.miz` file for players, free of any external dependencies.

You can also inject **briefings** and **kneeboards** from folders, and use a built-in **debugger** menu in-game.

[![Download the latest version](https://img.shields.io/github/v/release/goatorra/mizflow-releases?label=Download%20the%20latest%20version&logo=github&logoColor=white&style=for-the-badge)](https://github.com/goatorra/mizflow-releases/releases/latest)


## Quick Start Guide

1. **Create a project** — You have two options:
   - Run `mizflow create <project-name>` to scaffold a new project folder with all necessary files and an empty mission.  
   - Alternatively, create an empty folder anywhere on your system, place your existing `.miz` file inside, and run `mizflow init` to set up the project structure.
2. Open the project folder in [VS Code](https://code.visualstudio.com/), [Cursor](https://cursor.com/), or any editor you like—the workflow is file-based.
3. **Link scripts in the Mission Editor** — In a **Do Script** action: `run("path/to/script.lua")` (paths relative to your `scripts` folder).
4. **Optional** — Put briefing text/images in `briefing/`, kneeboard images in `kneeboard/`, then run `mizflow build` to merge them into the mission.
5. **Ship** — `mizflow dist` writes a player-ready mission under `dist/`, with MizFlow tooling removed.

## Mizflow commands overview

Below is an overview of all the commands you can use in MizFlow; each will be explained in detail in the following sections.

```
Usage: mizflow [options] [command]

DCS mission dynamic script injection and distribution tool

Options:
  -V, --version       output the version number
  -h, --help          display help for command

Commands:
  create <directory>  Create a MizFlow project. Scaffolds all necessary files and initializes an empty mission
  init [options]      Initialize the project. Adds this working directory in MizFlow's registry and creates the folder structure for briefings and kneeboards
  build               Build mission. Adds the briefings and kneeboards from your project to the miz file
  dist                Package mission for distribution
  help [command]      display help for command
```

### Create a DCS mission project

```bash
mizflow create <project-name>
```
This command will create a DCS mission folder along all necessary files.

>💡 The mission in this project will be already initialized, so it won't be necessary to run the MizFlow `init` command.

You can run this command any time you want to create a new MizFlow project. The project will be created in a subfolder named like the `<project-name>` argument you provide in the command.

### Open Your Project with an IDE

After creating your DCS mission project, it's highly recommended to open the project folder with a code editor or IDE (Integrated Development Environment). This will make it much easier to edit Lua scripts, manage your project files, and work with configuration files.

The most popular choice is [Visual Studio Code (VSCode)](https://code.visualstudio.com/), which is free and available for Windows, macOS, and Linux. VSCode offers:

- Syntax highlighting and autocompletion for Lua, JavaScript, and other languages
- Integrated terminal for running MizFlow commands
- Extensions for Git, formatting, and more

Other good editor options include:

- [Cursor](https://www.cursor.com/) (AI-powered, based on VSCode)
- [JetBrains WebStorm](https://www.jetbrains.com/webstorm/) or [IntelliJ IDEA](https://www.jetbrains.com/idea/) (commercial, with free trials)
- [Sublime Text](https://www.sublimetext.com/)
- [Vim](https://www.vim.org/) or [Neovim](https://neovim.io/) (for advanced users)

>💡 **Tip:** In VSCode or Cursor, you can open your project by right-clicking the folder and selecting "Open with Code" or "Open with Cursor", or by running `code .` or `cursor .` in your project directory if you have their command line tools installed.


### Initialize your DCS mission project

You can create a new mission from scratch if the miz file doesn't exist. Run this command:
```bash
mizflow init
```

This command also creates some internal configuration in the DCS mission file to resolve the working directory.
>⚠️ **Important:** If you move your project to a different location, you MUST run this command again.

The installer should have already created a global configuration folder on your computer, typically located at `C:\ProgramData\MizFlow`.
However, if it doesn't exist, the first time you run the `init` command, MizFlow will automatically create it.

This folder stores MizFlow's global settings and should not be changed unless you know what you're doing.  

To avoid exposing your project paths inside the mission file, MizFlow shares this folder as a network path `\\localhost\mizflow`, which contains a registry mapping project names to their actual locations on your computer.

>ℹ️ Creating this share requires administrator privileges, so **Windows will prompt you for permission** the first time.

Only the Built-in Users group on your computer will have read access to this share, and your Windows Firewall will block external access for security.

You can view your shared folders by running `fsmgmt.msc` and checking the `Shares` section in the pop-up window, or by executing the `net share` command in a terminal.

You can also place your existing mission file in your project and name it `mission.miz`, then run this command to inject the MizFlow script.  
If you prefer to keep your mission file's original name, you can do so. Just update your [`missionFilePath`](#configuration-file) configuration to match your mission's filename.

#### Resetting the mission internal configuration

If you want to overwrite the existing internal configuration, you can use the `--reset` option:
```bash
mizflow init --reset
```

This is useful if you copy an existing `.miz` file from another MizFlow project.

If you don't reset the configuration in this situation, the mission file will remain linked to its previous project path.


## Link your external lua scripts from DCS Mission Editor

Open your project's `mission.miz` file using the `DCS Mission Editor`.

### Actions

Create a `Do Script` action in the Mission Editor with the following content:

```lua
run("path/to/script.lua")
-- Example: run('triggers/mizflow-example/do_something.lua')
```

By default, the base directory of the specified path will be the `scripts` directory of your project (see your [`scriptsDir`](#configuration-file) configuration).\
The content of these linked scripts will be updated in the mission if you edit them.

>⚠️ **Important:** Use forward slashes (`/`) in script paths, as backslashes (`\`) are escape characters in `Lua` and will cause issues in your mission.

>💡 **VSCode Tip:**  
> To quickly link a Lua script in the Mission Editor, you can copy its relative path in VSCode:
> 1. Right-click the script file in the Explorer and select `Copy Relative Path`.
> 2. By default, VSCode uses backslashes (`\`) on Windows. \
To always use forward slashes (`/`), open `Settings` (`Ctrl+,`), search for `explorer.copyRelativePathSeparator`, and set it to `/` (forward).
> 3. Remove the `scripts/` prefix from the pasted path before using it in your `run("...")` call. 

### Conditions

For a condition, create a `Lua Predicate` condition in the Mission Editor with the following content:

```lua
return run("path/to/script.lua")
-- Example: return run('triggers/mizflow-example/if_always.lua')
```
>⚠️ **Important:** For conditions, remember to use the `return` keyword in the Lua Predicate action 
and also in the referenced script code to properly return the condition result to `DCS`.


## Lua scripts naming convention

To quickly find the script you want to edit, you can name the lua scripts following this convention:

```bash
📁 scripts/
    📁 blue/                                                # groups of blue coalition
        📁 airplane/                                        # airplane groups
            📁 airplane-1/                                  # group name
                📁 triggered/                               # triggered actions for the group 
                    📄 triggered-action-1.lua               # use the triggered action name in the filename
                    📄 triggered-action-2.lua
                📁 waypoints/                               # waypoint actions for the group 
                    📁 01_waypoint-name-1/
                        📄 01_if-action-1.lua               # condition to start the waypoint action
                        📄 01_then-action-1.lua             # code to run as the waypoint action
                        📄 01_until-action-1-complete.lua   # condition to stop the waypoint action
                    📁 02_orbit-and-egress/                 # another waypoin example: contains two actions and a transition condition
                        📄 01_then_orbit.lua                # code to run as the "orbit" waypoint action
                        📄 01_to_02_if-orbit-complete.lua   # transition condition: it's the stop condition for "orbit" (01) and also the start the condition for "egress" (02)
                        📄 02_then_egress.lua               # code to run as the "egress" waypoint action
        📁 ground/                                          # ground groups (follow the same structure as the airplane groups)
        📁 helicopter/                                      # helicopter groups (follow the same structure as the airplane groups)
        📁 naval/                                           # naval groups (follow the same structure as the airplane groups)
    📁 neutral/                                             # groups of neutral coalition (follow the same structure as the blue coalition)
    📁 red/                                                 # groups of red coalition (follow the same structure as the blue coalition)
    📁 triggers/                                            # trigger rules
        📁 trigger-name-1/
            📄 if.lua                                       # use "if.lua" to represent a condition
            📄 then.lua                                     # use "then.lua" to represent an action
        📁 trigger-name-2/                       
            📄 if_condition-1.lua                           # Multiple "if_" prefixed files for conditions (not recommended practice)
            📄 if_condition-2.lua
            📄 then_action-1.lua                            # Multiple "then_" prefixed files for actions
            📄 then_action-2.lua                    
```

But remember, this is only a **convention**, you can place your scripts under the `/scripts` directory as you wish.

>💡 You don't need to use lua scripts for everything, sometimes it's easier to use the built-in mission editor actions or conditions. Feel free to combine them with scripts in the easiest and most effective way for your workflow. 


## Distribute your mission

Once you are happy with your mission, you can inject all external scripts you've been working on.

Run this command, and a packaged mission will be created in the `/dist` directory of your project.
```bash
mizflow dist
```
A distribution version of your mission will be created in the `/dist` directory of your project.

This version will have all your external scripts included. The MizFlow script and the debugger functions and assets will be removed from it.

You can share this version, it will work for **everyone**.


## Briefing

Mizflow isn’t just about scripts, you can also use it to add briefing texts and images for each coalition and also for the multiplayer server.

Simply organize your briefing content within the `briefing` folder.

### Setting up the briefing structure

If the briefing folder is not already there, initialize your project running: 
```bash
mizflow init
```

This will generate the necessary folders and files in the project to write your briefing texts and to place your briefing images inside.

```bash
📁 briefing/                     
    📁 blue/                      # briefing contents for blue coalition
        📄 task.txt               # briefing text for blue coalition
        📄 ...                    # (place blue-coalition pictures here)  
    📁 red/                       # briefing contents for red coalition 
        📄 ...                    # (same structure as the blue coalition)
    📁 neutrals/                  # briefing contents for neutrals coalition
        📄 ...                    # (same structure as the blue coalition)
    📄 situation.txt              # situation text (will be shown to all coalitions)
    📄 title.txt                  # mission title (sortie)
    📄 ...                        # (place here the pictures to be shown on the server briefing screen in multiplayer)  
```

For briefing images, use `png`, `jpg`, or `bmp` formats. We recommend a resolution of `1024x1024` pixels `(1:1 aspect ratio)` for optimal display.

Image sequence in the briefing follows alphabetical order based on filenames, so consider using numerical prefixes to control the display order.

### Building briefings into your mission

When your briefing content is ready, execute:
```bash
mizflow build
```

This command integrates your briefing materials directly into the mission file.


## Kneeboards

Mizflow also allows you to inject custom Kneeboard pages into your mission.

To do this, simply place your images in the `kneeboard` folder.

### Creating the kneeboard folder structure

**After adding your Player/Client units** in the mission editor, initialize your project again running:
```bash
mizflow init
```
This will generate the necessary folders in the project to place your kneeboard files inside.

>⚠️ **Note:** You can run this command multiple times if you add more units to your mission. \
You can also delete these folders (or leave them empty) if you no longer need them.

Kneeboard files should be images in `png`, `jpg`, or `bmp` format. The recommended image resolution is `768x1024` pixels `(3:4 aspect ratio)`.

The kneeboard pages shown in-game will depend on which folder you place the images in:

```bash
📁 kneeboard/                              # kneeboard pages for everyone
    📁 blue/                               # kneeboard pages only for blue coalition
        📁 FA-18C_hornet/                  # kneeboard pages only for F-18 units 
            📄 M01-startup.png
            📄 M02-route.png
            📄 M03-objectives.png
        📁 F-16C_50/                       # kneeboard pages only for F-16 units
            📄 M01-startup.png  
            📄 M02-route.png
            📄 M03-objectives.png
        📄 C01-communications.png
        📄 C02-bullseye.png
        📄 C03-threats.png
    📁 red/                                # kneeboard pages only for red coalition 
        📄 ...                             # (follow the same structure as the blue coalition)
    📁 neutrals/                           # kneeboard pages only for neutrals coalition 
        📄 ...                             # (follow the same structure as the blue coalition)
    📄 01-situation.png
    📄 02-weather.png
```

The filenames of your images determine the order in which kneeboard pages appear, so it's best to use numerical or alphanumeric prefixes to control their sequence.

Note that images for coalitions and modules are all copied into the same folder, and will be sorted alphabetically in-game. 

In the example above, the prefixes 'C' (for Coalition), and 'M' (for Module) are just suggestions for organizing your kneeboard files; you can use any naming convention that helps you keep them organized.
The global pages are kept separate from coalition and module pages, so you don't need to use a letter prefix for them.

>⚠️ **Note:** DCS does not support coalition-specific kneeboards; kneeboards can only be global or module-specific. \
 Internally, coalition kneeboard files are copied to all modules within that coalition. \
 To prevent kneeboard pages from appearing in the wrong aircraft, **do not create kneeboard folders for the same module in different coalitions**.

### Injecting your kneeboards into the mission

Once you're satisfied with your kneeboard contents, run:
```bash
mizflow build
```

This will add or update the kneeboard pages within your mission file.


## Debugger

The debugger allows you to inspect and manipulate flag values in your mission while it's running, as well as run custom macros for testing and debugging.

### How to use the debugger

1. Make a copy of `debugger.sample.lua` and save it as `debugger.lua` in your project.
2. Edit the copied file according to your requirements. **You can remove the sections that you don't need.**
3. Launch your mission in DCS and open the communications menu in-game.
4. Go to `F10. Other...` and select `Debugger...`.

You will see options to inspect and modify the flags you listed, assign preset values, increment/decrement by defined steps, and run any macros you have added.

```lua
return {
    -- flag names you want to watch or change during your mission
    flags = {
        "FLAG_A",
        "FLAG_B",
    },
    flagAssignments = {
        -- preset values you can assign to each flag from the debugger menu (other than just 0 or 1)
        values = { 50, 100 },
        -- step amounts for incrementing or decrementing the flag value (other than just 0 or 1)
        -- each step will be available in the debugger menu as both positive and negative
        steps = { 10, 20 },
    },
    -- lua functions to run from the debugger menu, this feature allows advanced control over the mission by running custom code
    macros = {
        ["your macro title"] = function()
            -- type your lua code here
        end
    }
}
```

>💡**Tip:** You can edit the `debugger.lua` file while the mission is running. To reload the debugger configuration and see updated options and values, select `F10. Other...` > `Debugger...` > `Reload Config` in the menu.


## Debug assets

In addition to the debugger, you can create triggers, groups, waypoints and trigger zones specifically for debugging your mission. \
With some scripting, you can force certain situations to occur or spawn units that replicate the player or other AI units under specific conditions.

Name these mission triggers, groups, waypoints or trigger zones with the prefix `Debug-` (case insensitive). \
This ensures that all such debug-related elements will be automatically removed from the mission when you create the distribution version by running:
```bash
mizflow dist
```

## Configuration file

You can customize all paths and filenames used by MizFlow if you edit the `mizflow-config.lua` file.

Do not delete this file. It must exist to letting the configuration values to be read from the DCS mission editor.

```lua
return {
    missionFilePath = "mission.miz",        -- mission file path
    scriptsDir = "scripts",                 -- scripts directory
    briefingDir = "briefing",               -- briefing directory
    kneeboardDir = "kneeboard",             -- kneeboard directory
    debuggerFilePath = "debugger.lua",      -- debugger file path
    cacheDir = ".mizflow",                  -- cache directory
    distributionDir = "dist",               -- distribution directory
    distributionFileName = "mission.miz"    -- distribution file name
}
```

>⚠️ **Note:** if you edit this configuration and you are using `Git` (you should 😉), make sure your `.gitignore` file includes your `cache` and `distribution` directories.
