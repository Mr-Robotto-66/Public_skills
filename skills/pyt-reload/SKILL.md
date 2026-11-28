---
name: pyt-reload
description: >
  Enforce the importlib.reload() hot-reload pattern in ArcGIS Python Toolbox
  files (.pyt). Use this whenever reading, editing, or reviewing any .pyt file,
  or when a user asks about module caching, hot-reload, or why .py changes are
  not picked up without restarting ArcGIS Pro.
argument-hint: "[path-to.pyt]"
---

# ArcGIS Python Toolbox — Hot-Reload Skill

## Why This Matters

ArcGIS Pro caches imported Python modules in `sys.modules`. A plain `import`
statement inside `execute()` reuses the cached module on every tool run after
the first — **edits to the `.py` file on disk are silently ignored** until
ArcGIS Pro restarts.

The fix is three lines added to every `execute()` that imports a project module:

```python
import importlib
import my_module                       # or: import my_module as alias
importlib.reload(my_module)
MyClass = my_module.MyClass            # re-fetch class references after reload
```

Without `importlib.reload()`, a developer editing `my_module.py` and
re-running the tool will see the old behaviour every time — a confusing and
hard-to-diagnose bug.

## The Correct Pattern

### Minimal (module-level names only)

```python
def execute(self, parameters, messages):
    import importlib
    import my_module
    importlib.reload(my_module)
    # use my_module.SomeFunction() directly
```

### With class re-fetch (most common case)

```python
def execute(self, parameters, messages):
    import importlib
    import my_module
    importlib.reload(my_module)
    ExtractionParams = my_module.ExtractionParams   # re-fetch after reload
    run = my_module.run

    params = ExtractionParams(...)
    run(params)
```

### When `importlib` is already imported at module top-level

If `import importlib` already appears at the top of the `.pyt` file, the
in-`execute()` import is redundant — just call `importlib.reload()`:

```python
# top of file
import importlib

class MyTool(object):
    def execute(self, parameters, messages):
        import my_module
        importlib.reload(my_module)
        MyClass = my_module.MyClass
```

## What to Reload vs. What NOT to Reload

| Module type | Reload? | Reason |
|---|---|---|
| Project `.py` files (e.g. `data_extractor_tool`) | **Yes** | Actively developed; changes must be picked up |
| `arcpy` | **No** | ArcGIS built-in; reloading causes instability |
| Standard library (`os`, `sys`, `pathlib`, `re`, …) | **No** | No benefit; potential side effects |
| Third-party packages (`pandas`, `openpyxl`, …) | **No** | Large; not edited alongside the toolbox |

**Rule of thumb:** only reload modules whose `.py` file lives in the same
repository as the `.pyt`.

## Step-by-Step Audit Workflow

When reading, editing, or reviewing any `.pyt` file:

### 1. Read the `.pyt`

Locate every `execute()` method (one per tool class).

### 2. Find project-module imports

Inside each `execute()`, find every `import` statement whose module is a
project `.py` file. Ignore `arcpy`, stdlib, and third-party packages.

```python
# These need the reload pattern:
import data_extractor_tool as extractor
import my_helper_module

# These do NOT:
import arcpy
import os
import pandas
```

### 3. Check for the reload pattern

For each project-module import, verify **all three** elements are present:

- [ ] `import importlib` appears before `importlib.reload()`
- [ ] `importlib.reload(<module>)` is called **immediately after** the import
- [ ] Any names imported via `from <module> import <Name>` are re-fetched as
      `<Name> = <module>.<Name>` **after** the reload call

### 4. Apply the pattern if missing

If any element is missing, apply the fix directly — do not just flag it.
Insert the missing lines in the correct order:

```
import importlib          ← add if missing
import <module>           ← already there (usually)
importlib.reload(<module>) ← add if missing
<Class> = <module>.<Class> ← add for each class used from that module
```

### 5. Leave correct patterns alone

If the reload pattern is already complete and correct, make **no changes**.
Do not reformat, reorder, or annotate correct code.

## Complete Example

The canonical correct pattern in a `.pyt` `execute()` method (e.g., `DataExtractor.pyt` delegating to `data_extractor_tool.py`):

```python
def execute(self, parameters, messages):
    import importlib
    import data_extractor_tool as extractor
    importlib.reload(extractor)
    ExtractionParams = extractor.ExtractionParams
    run = extractor.run

    params = ExtractionParams(
        name=parameters[0].valueAsText,
        # … remaining parameters …
    )
    run(params)
```

## Separate Concern: Toolbox Refresh in Catalog

The `importlib.reload()` pattern handles **Python module caching** only.
The `.pyt` toolbox file itself is also cached by ArcGIS Pro. After editing
the `.pyt` file, always:

1. In the Catalog pane, right-click the toolbox → **Refresh**

This is independent of module reloading and must be done separately whenever
the `.pyt` itself changes (new parameters, new tool classes, etc.).

## Verification

After applying the pattern:

1. Edit the external `.py` module (e.g., change a default value or log message).
2. Re-run the tool from ArcGIS Pro **without restarting**.
3. The change should take effect immediately — no restart needed.
4. If changes are still not picked up, verify `importlib.reload()` is called
   **inside** `execute()`, not at module import time.
