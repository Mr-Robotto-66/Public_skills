---
name: pyt-params
description: >
  Update ArcGIS Python Toolbox (.pyt) parameter descriptions in the companion
  XML metadata file. Use this whenever adding, modifying, or removing parameters
  in a .pyt toolbox, or when parameter help text shows "No description available"
  in the ArcGIS tool dialog.
argument-hint: "[path-to.pyt] [optional: parameter names or 'all']"
---

# ArcGIS Python Toolbox — Parameter Metadata Skill

## Critical Fact

**ArcGIS ignores `param.description` set in Python code.** Setting `.description` on an `arcpy.Parameter` object has **no effect** on the tool dialog help text. Parameter descriptions are read exclusively from the companion XML metadata file.

**Anti-pattern — never do this:**
```python
param.description = "This text will never appear in the dialog"
```

## XML File Naming Convention

Each tool class in a `.pyt` gets its own XML metadata file:

```
{ToolboxFileName}.{ToolClassName}.pyt.xml
```

- **ToolboxFileName**: The `.pyt` filename without extension (e.g., `MyToolbox` from `MyToolbox.pyt`)
- **ToolClassName**: The Python class name of the tool (from `self.tools = [ToolClassName]`)

A single `.pyt` can contain multiple tools, each with a separate XML file. There is also a toolbox-level XML file (`{ToolboxFileName}.pyt.xml`) that describes the toolbox itself — do not confuse the two.

**Examples:**
| `.pyt` file | Tool class | XML metadata file |
|---|---|---|
| `StripSdeCredentials.pyt` | `StripSdeCredentials` | `StripSdeCredentials.StripSdeCredentials.pyt.xml` |
| `MyTools.pyt` | `BufferTool` | `MyTools.BufferTool.pyt.xml` |
| `MyTools.pyt` | `ClipTool` | `MyTools.ClipTool.pyt.xml` |

All XML files live in the **same directory** as the `.pyt` file.

## XML Structure Reference

```xml
<?xml version="1.0" encoding="UTF-8"?>
<metadata xml:lang="en">
	<Esri>
		<CreaDate>YYYYMMDD</CreaDate>
		<CreaTime>HHMMSSnn</CreaTime>
		<ArcGISFormat>1.0</ArcGISFormat>
		<SyncOnce>TRUE</SyncOnce>
	</Esri>
	<tool name="ToolClassName" displayname="Tool Label" toolboxalias="toolbox_alias">
		<parameters>
			<param name="param_name" displayname="Display Name" datatype="DataType"
			       direction="Input|Output" type="Required|Optional|Derived"
			       expression="param_name">
				<dialogReference>&lt;p&gt;Help text shown when user clicks the parameter in the tool dialog.&lt;/p&gt;</dialogReference>
				<pythonReference>&lt;p&gt;Help text shown in Python/scripting documentation.&lt;/p&gt;</pythonReference>
			</param>
			<!-- repeat for each parameter -->
		</parameters>
		<summary>&lt;p&gt;Tool summary from self.description.&lt;/p&gt;</summary>
		<usage>&lt;p&gt;Usage instructions for the tool.&lt;/p&gt;</usage>
	</tool>
</metadata>
```

## Attribute Mapping (Python → XML)

| Python (`arcpy.Parameter`) | XML `<param>` attribute | Notes |
|---|---|---|
| `name="param_name"` | `name="param_name"` | Must match exactly |
| `displayName="Friendly Name"` | `displayname="Friendly Name"` | Note: lowercase `n` in XML |
| `datatype="GPString"` | `datatype="GPString"` | Exact datatype string |
| `direction="Input"` | `direction="Input"` | `Input` or `Output` |
| `parameterType="Required"` | `type="Required"` | `Required`, `Optional`, or `Derived` |
| *(name repeated)* | `expression="param_name"` | Same as `name` |

## HTML Encoding in Description Text

Description text inside `<dialogReference>` and `<pythonReference>` must use **HTML-encoded HTML tags**:

```xml
<!-- CORRECT: HTML entities for angle brackets -->
<dialogReference>&lt;p&gt;This text appears in the tool dialog.&lt;/p&gt;</dialogReference>

<!-- WRONG: Raw HTML tags -->
<dialogReference><p>This will break the XML parser.</p></dialogReference>
```

For multi-paragraph or formatted descriptions:
```xml
<dialogReference>&lt;p&gt;First paragraph.&lt;/p&gt;&lt;p&gt;Second paragraph.&lt;/p&gt;</dialogReference>
```

For bullet lists:
```xml
<dialogReference>&lt;p&gt;Choose a mode:&lt;/p&gt;&lt;ul&gt;&lt;li&gt;Option A — does X&lt;/li&gt;&lt;li&gt;Option B — does Y&lt;/li&gt;&lt;/ul&gt;</dialogReference>
```

## Step-by-Step Workflow

When adding, modifying, or removing parameters in a `.pyt` file:

### 1. Read the `.pyt` to identify tools

Find the `Toolbox` class and read `self.tools`:
```python
class Toolbox(object):
    def __init__(self):
        self.label = "My Toolbox"
        self.alias = "mytoolbox"
        self.tools = [ToolA, ToolB]  # ← these are the tool classes
```

### 2. Extract parameter definitions

For each tool class, read `getParameterInfo()` and collect:
- `name` — internal parameter name
- `displayName` — label shown in the dialog
- `datatype` — ArcGIS data type string
- `parameterType` — `Required`, `Optional`, or `Derived`
- `direction` — `Input` or `Output`

Also read `self.description` from the tool's `__init__` for the `<summary>`.

### 3. Get description text

If the user hasn't provided help text for each parameter:
- Ask the user for descriptions, OR
- Derive reasonable descriptions from the parameter name, datatype, and surrounding code context

### 4. Read or create the XML file

- Look for `{PytFileName}.{ToolClassName}.pyt.xml` in the same directory
- If it exists, read it and update in place
- If missing, create it from the template in the "XML Structure Reference" section above
- Use the current date for `<CreaDate>` (format: `YYYYMMDD`) and current time for `<CreaTime>` (format: `HHMMSSnn`, e.g., `12180900`)

### 5. Update `<param>` entries

For each parameter from `getParameterInfo()`:
- If a matching `<param name="...">` exists in the XML, update its attributes and description text
- If no match exists, add a new `<param>` element
- If a `<param>` exists in XML but not in the Python code, remove it (the parameter was deleted)
- Preserve the same order as `getParameterInfo()` returns

### 6. Update `<summary>` and `<usage>`

- Set `<summary>` from the tool's `self.description`, wrapped in `&lt;p&gt;...&lt;/p&gt;`
- If `<usage>` exists, update it; if not, optionally add it with a brief usage instruction

### 7. Do NOT modify the Python code

- Do **not** add `param.description = "..."` lines — they have no effect
- Only modify the XML file for parameter help text

## Verification Steps

After updating the XML:

1. In ArcMap: right-click the toolbox in ArcToolbox → "Remove", then re-add it. ArcMap caches XML metadata aggressively.
2. In ArcGIS Pro: right-click the toolbox → "Refresh". Or remove and re-add from Catalog.
3. Open the tool dialog and click each parameter — the help pane on the right should display the description text.
4. If text still shows "No description available", verify:
   - The XML filename matches `{PytFileName}.{ToolClassName}.pyt.xml` exactly (case-sensitive on some systems)
   - The `<param name="...">` matches the Python `name=` value exactly
   - The `<tool name="...">` matches the Python class name exactly
   - The `toolboxalias` matches `self.alias` from the `Toolbox` class
