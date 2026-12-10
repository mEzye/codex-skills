# Setup

Cua Driver is an MIT-licensed program by Cua AI: https://github.com/trycua/cua, folder `libs/cua-driver`.
This skill was checked with version 0.73.7 on Windows 10 x64. Administrator rights are not needed.

| What | Where |
| --- | --- |
| Program | `%LOCALAPPDATA%\Programs\Cua\cua-driver\bin\cua-driver.exe` |
| Package and settings | `%USERPROFILE%\.cua-driver\` |

## 1. Install

Ask the user first. Then run this from the skill folder:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\setup.ps1
```

The script is safe to run again. It:

- skips the download if `cua-driver --version` already works;
- downloads `https://cua.ai/driver/install.ps1` to a temporary file and runs it with `-NoAutoStart -NoConnect -NoTest`;
- turns telemetry off before and after the install;
- does not change agent settings.

The official installer prints its own "Next steps", such as `connect` and `skills install`. Do not follow them: they change agent settings. Continue with step 2 below.

The official installer also adds the program folder to the user PATH. Pass `-NoPathUpdate` to prevent that.
Pass `-Version 0.73.7` to install the version this skill was checked with.

## 2. Connect the agent

This changes the agent's settings. Ask the user first.

**Claude Code:**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\setup.ps1 -ConnectClaude
```

It adds the server `cua-driver` for the current user. An existing server with that name is left as is.

**Any other MCP client:** add a stdio server in its settings. Write the full path, because many clients do not expand `%LOCALAPPDATA%`. The script prints the path. In JSON, double every backslash.

```json
{
  "mcpServers": {
    "cua-driver": {
      "command": "<full path to cua-driver.exe>",
      "args": ["mcp", "--direct"],
      "env": {
        "CUA_DRIVER_RS_TELEMETRY_ENABLED": "false",
        "CUA_TELEMETRY_ENABLED": "false"
      }
    }
  }
}
```

With `--direct` no separate service is needed.

The driver can also help (read from its help, only the printing was tried):

- `cua-driver mcp-config --client <name> --no-skills` prints a config. Without `--no-skills` it also installs Cua's own skill pack. Version 0.73.7 prints single backslashes in JSON paths: double them.
- `cua-driver connect --dry-run` shows which agents it would connect. Without `--dry-run` it changes their settings and installs the skill pack.

## 3. Restart

Restart the agent or open a new chat. The tools may not appear at once.

## 4. Check

1. `health_report {}` must say `overall: ok`.
2. `list_windows {"on_screen_only": true}` must list the open windows.

If it fails:

- **No tools:** check the path in the agent settings, then restart the agent again.
- **`session_active` fails:** the agent runs as a service or over SSH, without a desktop. Start it in the user's own Windows session.
- **`cua-driver call` says the daemon is not running:** that is normal here. Use the MCP tools.

## Update

Ask first, close programs that use the driver, then:

```powershell
cua-driver check-update
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\setup.ps1 -Force
```

After an update, read `get_guide` again: tools may have changed.

## Remove

Not tested. Ask the user first.

1. Disconnect the agent. Claude Code: `claude mcp remove cua-driver --scope user`. Others: delete the `cua-driver` entry.
2. Close the agent, so that no `cua-driver.exe` is running. Otherwise the uninstaller asks for administrator rights.
3. Let the user run the official uninstaller in PowerShell. It asks before each deletion:

```powershell
$file = Join-Path $env:TEMP 'cua-uninstall.ps1'
Invoke-WebRequest https://cua.ai/driver/uninstall.ps1 -OutFile $file -UseBasicParsing
powershell -NoProfile -ExecutionPolicy Bypass -File $file
Remove-Item $file
```
