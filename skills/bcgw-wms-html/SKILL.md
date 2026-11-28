---
name: bcgw-wms-html
description: >
  Stream live public BC Geographic Warehouse (BCGW) layers into standalone HTML and Leaflet
  maps via DataBC OpenMaps WMS (openmaps.gov.bc.ca/geo/pub/) with GeoServer CQL definition
  queries, custom SLD symbology, and lazy collapsible legend groups without embedding vector
  data or inflating HTML file size. Use when adding live BCGW layers to a web or standalone
  HTML map, filtering OpenMaps WMS layers with cql_filter, customizing WMS symbols with
  sld_body, or debugging blank/404 OpenMaps WMS overlays in Leaflet.
---

# Live BCGW WMS Layers in HTML / Leaflet Maps

Stream public BC Geographic Warehouse (BCGW) datasets directly into Leaflet maps as transparent
PNG tiles from DataBC's public GeoServer (`openmaps.gov.bc.ca/geo/pub/`) instead of embedding
GeoJSON vectors. Adding a WMS overlay adds only a few kilobytes of config/code and fetches tiles
on demand only when toggled on.

## When to Use WMS vs. Embedded Vectors

- **Use live BCGW WMS** for province-wide reference layers, heavy datasets (parcels, streams,
  roads, water licences), overlays needed outside the study area, or when HTML file size must
  stay small and live current data is preferred.
- **Embed clipped vectors instead** when the HTML must work offline, the source dataset is not
  published publicly on `openmaps.gov.bc.ca`, a frozen snapshot from the run date is required,
  or rich client-side popups/filtering are needed without JSONP.

## Public Endpoint Pattern

Every public BCGW dataset published on the [BC Data Catalogue](https://catalogue.data.gov.bc.ca/)
uses the same per-layer GeoServer OWS/WMS URL:

```text
Base URL:   https://openmaps.gov.bc.ca/geo/pub/<SCHEMA.OBJECT_NAME>/wms
Layer name: pub:<SCHEMA.OBJECT_NAME>
```

Supports `EPSG:3857` (Leaflet's default Web Mercator), transparent `image/png`, `cql_filter`,
and custom `sld_body`.

## Pre-Flight Verification Workflow (Do This Before Coding)

Never assume a BCGW object name or attribute filter works on OpenMaps without testing it live.
Silent failures on GeoServer return an XML exception instead of a PNG, making the overlay appear
blank in Leaflet.

1. **Check public WMS availability (`GetCapabilities`)**:
   ```text
   https://openmaps.gov.bc.ca/geo/pub/<SCHEMA.OBJECT_NAME>/wms?service=WMS&version=1.3.0&request=GetCapabilities
   ```
   - `200 OK` confirms the layer is public and lists built-in styles and scale limits.
   - `404 Not Found` means the object name is internal-only or published under a different view name.
2. **Sample real attribute values via WFS JSON** before writing a `cql_filter`:
   ```text
   https://openmaps.gov.bc.ca/geo/pub/<SCHEMA.OBJECT_NAME>/ows?service=WFS&version=2.0.0&request=GetFeature&typeName=pub:<SCHEMA.OBJECT_NAME>&count=10&outputFormat=application/json
   ```
   Verify exact column names, casing, trailing spaces, and `null` values.
3. **Test `GetMap` with the exact Leaflet parameters** (`layers`, `styles`, `cql_filter`, `sld_body`):
   ```text
   https://openmaps.gov.bc.ca/geo/pub/<SCHEMA.OBJECT_NAME>/wms?service=WMS&version=1.1.1&request=GetMap&layers=pub:<SCHEMA.OBJECT_NAME>&styles=&bbox=-13398000,6563000,-13393000,6568000&width=256&height=256&srs=EPSG:3857&format=image/png&transparent=true&cql_filter=<URL_ENCODED>&sld_body=<URL_ENCODED>
   ```
   Confirm `Content-Type: image/png` (not `text/xml`) and a non-blank byte size (an empty
   256x256 transparent PNG is typically ~1.7 KB; rendered features produce a larger PNG).

## Common BCGW OpenMaps Gotchas

- **`_SP` tables vs. `_SV` / `_SVW` public views**: Many base spatial tables (`*_SP`) return
  `404` on `/geo/pub/` while a public spatial view (`*_SV` or `*_SVW`) is live (for example,
  `WHSE_WATER_MANAGEMENT.WLS_WATER_RIGHTS_LICENCES_SV` instead of `..._SP`). Some internal BCGW
  layers have no public equivalent at all — search the BC Data Catalogue for an alternate public
  layer or clip and embed the internal layer instead.
- **Trailing spaces in description columns**: Some BCGW text fields contain trailing whitespace
  (e.g., `'01A - Domestic '`), causing exact `IN (...)` matches to return zero features. Prefer
  code columns (e.g., `PURPOSE_USE_CODE`) or inspect live values with WFS first.
- **SQL / CQL `NULL` exclusion**: `COL <> 'Value'` and `COL NOT IN (...)` silently drop rows
  where `COL` is `NULL`. Include `COL IS NULL OR COL <> 'Value'` whenever nulls should be kept.
- **CORS on local `file://` HTML files**:
  - `L.tileLayer.wms()` works cleanly from `file://` because browsers load cross-origin `<img>`
    tiles without CORS.
  - Standard `fetch()` calls (WMS `GetFeatureInfo` or WFS `GetFeature`) are blocked by CORS
    because `openmaps.gov.bc.ca` does not send wildcard `Access-Control-Allow-Origin`. If click
    popups are needed on local HTML files, use GeoServer's JSONP output (`text/javascript`).
- **Scale limits (`MaxScaleDenominator`)**: Always add a `MaxScaleDenominator` (e.g., `250000`)
  to dense province-wide polygon layers like parcel cadastre so zoomed-out views stay responsive.
  Conversely, sending custom `sld_body` overrides overly restrictive default DataBC scale cutoffs
  when a layer needs to stay visible at regional zoom.
- **Multiple filtered overlays from one BCGW layer**: You can point two or more overlays at the
  same BCGW WMS endpoint with different `cql_filter` and `sld_body` rules to split categories
  into separate toggleable layers with distinct symbology.

## Leaflet Implementation Blueprint

### 1. Declarative Layer Config

Keep layer definitions data-driven so filters, styles, and legend swatches stay in sync:

```js
const WMS_LAYERS = [
  {
    id: "example_points",
    name: "Example Points",
    url: "https://openmaps.gov.bc.ca/geo/pub/SCHEMA.LAYER_SV/wms",
    wmsLayer: "pub:SCHEMA.LAYER_SV",
    cql: "STATUS = 'Active'",
    geom: "point", // "point" | "line" | "polygon"
    style: { shape: "circle", fill: "#0066ff", stroke: "#ffffff", size: 7, maxScale: 2500000 }
  },
  {
    id: "example_lines",
    name: "Example Lines",
    url: "https://openmaps.gov.bc.ca/geo/pub/SCHEMA.LINES_SP/wms",
    wmsLayer: "pub:SCHEMA.LINES_SP",
    cql: null,
    geom: "line",
    style: { stroke: "#e66101", width: 2, dash: "6 4" }
  },
  {
    id: "example_polys",
    name: "Example Polygons",
    url: "https://openmaps.gov.bc.ca/geo/pub/SCHEMA.POLYS_SVW/wms",
    wmsLayer: "pub:SCHEMA.POLYS_SVW",
    cql: "OWNER_TYPE NOT IN ('Crown Provincial')",
    geom: "polygon",
    style: { fill: "#7a7a7a", fillOpacity: 0.25, stroke: "#4d4d4d", width: 0.8, maxScale: 250000 }
  }
];
```

### 2. Non-Interactive Custom Panes

Place polygon overlays below vector boundaries and point/line overlays above boundaries, with
`pointer-events: none` in CSS so clicks pass through to underlying interactive layers:

```css
.leaflet-wmspoly-pane, .leaflet-wms-pane { pointer-events: none; }
```

```js
map.createPane("wmspoly").style.zIndex = 435; // below detail vectors / boundaries
map.createPane("wms").style.zIndex = 465;     // above boundaries, below selection highlight
```

### 3. Compact OGC SLD 1.0.0 Builder

In OGC SLD 1.0.0, standard `<WellKnownName>` values are `circle`, `square`, `triangle`, `star`,
`cross`, and `x` — render a diamond using `square` plus `<Rotation>45</Rotation>` placed **after**
`<Size>` inside `<Graphic>`:

```js
function buildSld(spec) {
  const st = spec.style || {};
  const scale = st.maxScale ? `<MaxScaleDenominator>${st.maxScale}</MaxScaleDenominator>` : "";
  let sym = "";
  if (spec.geom === "point") {
    const diamond = st.shape === "diamond";
    const wkn = diamond ? "square" : (st.shape || "circle");
    sym = `<PointSymbolizer><Graphic><Mark><WellKnownName>${wkn}</WellKnownName>` +
      `<Fill><CssParameter name='fill'>${st.fill || "#0066ff"}</CssParameter></Fill>` +
      `<Stroke><CssParameter name='stroke'>${st.stroke || "#ffffff"}</CssParameter>` +
      `<CssParameter name='stroke-width'>1</CssParameter></Stroke></Mark>` +
      `<Size>${st.size || 7}</Size>${diamond ? "<Rotation>45</Rotation>" : ""}` +
      `</Graphic></PointSymbolizer>`;
  } else if (spec.geom === "line") {
    const dash = st.dash ? `<CssParameter name='stroke-dasharray'>${st.dash}</CssParameter>` : "";
    sym = `<LineSymbolizer><Stroke><CssParameter name='stroke'>${st.stroke || "#333333"}</CssParameter>` +
      `<CssParameter name='stroke-width'>${st.width || 2}</CssParameter>${dash}</Stroke></LineSymbolizer>`;
  } else if (spec.geom === "polygon") {
    sym = `<PolygonSymbolizer><Fill><CssParameter name='fill'>${st.fill || "#7a7a7a"}</CssParameter>` +
      `<CssParameter name='fill-opacity'>${st.fillOpacity ?? 0.25}</CssParameter></Fill>` +
      `<Stroke><CssParameter name='stroke'>${st.stroke || st.fill || "#4d4d4d"}</CssParameter>` +
      `<CssParameter name='stroke-width'>${st.width || 0.8}</CssParameter></Stroke></PolygonSymbolizer>`;
  }
  return `<StyledLayerDescriptor version='1.0.0' xmlns='http://www.opengis.net/sld'>` +
    `<NamedLayer><Name>${spec.wmsLayer}</Name><UserStyle><FeatureTypeStyle><Rule>` +
    `${scale}${sym}</Rule></FeatureTypeStyle></UserStyle></NamedLayer></StyledLayerDescriptor>`;
}
```

### 4. Lazy `L.tileLayer.wms()` Instantiation

Create each WMS layer only the first time the user toggles it on so initial page load makes zero
requests to `openmaps.gov.bc.ca`:

```js
const wmsCache = {};

function getWmsLayer(spec) {
  if (!wmsCache[spec.id]) {
    const opts = {
      layers: spec.wmsLayer,
      styles: "",
      format: "image/png",
      transparent: true,
      version: "1.1.1",
      sld_body: buildSld(spec),
      pane: spec.geom === "polygon" ? "wmspoly" : "wms",
      attribution: "BCGW / DataBC",
      maxZoom: 18
    };
    if (spec.cql) opts.cql_filter = spec.cql;
    wmsCache[spec.id] = L.tileLayer.wms(spec.url, opts);
  }
  return wmsCache[spec.id];
}
```

To use DataBC's built-in server style instead of custom SLD, omit `sld_body` and set
`styles: "<style_id>"` (from `GetCapabilities`). To change filters or styling interactively,
call `layer.setParams({ cql_filter: newFilter })` or `layer.setOpacity(value)`.

### 5. Collapsible Legend Group UX

When grouping multiple BCGW overlays in a custom Leaflet legend control:

- Start the group **collapsed and unchecked** by default (`open: false`, all layers off).
- Provide a chevron toggle (`▸`/`▾`) beside a **tri-state master checkbox** (`indeterminate = count > 0 && count < total`) to toggle all child layers together, and display an active count badge `(n/total)` when collapsed with active layers.
- Render matching inline `<svg width="16" height="11">` swatches from the same `style` object (circle, rotated diamond, solid/dashed line, translucent polygon) and add a `title` hint for scale-restricted layers (`Visible when zoomed in past 1:250,000`).
- Constrain the legend container inside `#map` (`#map .leaflet-top.leaflet-right { max-height: calc(100% - 24px); display: flex; flex-direction: column; }` and `overflow-y: auto` on the control) so expanding the group never overflows the map or covers attribution.

## Verification Checklist

- [ ] Initial page load sends **0 requests** to `openmaps.gov.bc.ca` while overlays are unchecked.
- [ ] Every toggled overlay loads `200 OK` `image/png` tiles (`naturalWidth > 0`, `0` broken images).
- [ ] Scale-restricted layers draw when zoomed inside their `MaxScaleDenominator` threshold.
- [ ] Clicking underlying map polygons/markers still works with WMS overlays enabled (`pointer-events: none`).
- [ ] Legend group collapses/expands cleanly and stays within the map viewport height.
- [ ] Standalone HTML file size increases by only a few kilobytes.
