---
name: report-html
description: Use when the user wants an HTML report, presentation, slide deck, or academic briefing (汇报), including when adapting existing material into a consulting-style HTML report.
---

# HTML Reports and Presentations

Agents deliver a self-contained HTML file that readers can open offline, read in a browser, and print to PDF. The report should make sense without JavaScript navigation or interaction.

## Give each page one main point

Agents use the title to state the finding when the evidence supports it. For example, “Wait times fell at two of the three clinics” tells readers what to look for in a chart. “Wait times fell” hides the exception. Keep units, sources, uncertainty, and caveats close to the claims they qualify.

Agents write in the language the user requests, otherwise matching the user’s language. In Chinese and English, short labels and parallel phrases often read faster than sentences. Use fuller prose when the user requests it or when a shorter version would change the meaning.

## Make comparisons easy to read

Agents choose a chart for a trend, a table for exact values, or a diagram for a relationship when it explains the point better than prose. Label axes and units, and choose scales that show the size of differences accurately. If a chart supports interaction, its print version must show the key comparisons without tooltips or controls.

Use a sans-serif stack that covers English and Chinese, such as `Arial, "Helvetica Neue", "PingFang SC", "Microsoft YaHei", sans-serif`. Establish hierarchy through type size, weight, spacing, and alignment. Use neutral backgrounds and text with a few shades of one accent hue. Keep contrast high and color meanings consistent. Direct labels or line styles help readers distinguish series in grayscale.

Leave space around the evidence. Unless requested, omit repeated elements such as headers, footers, logos, and running titles, except for page numbers. Avoid decorative graphics, gradients, shadows, and motion. Keep the document free of floating controls, navigation buttons, help text, and notifications.

## Keep source links out of the prose

Agents cite external evidence with numbers such as `[1]` and list the sources at the end in order of first citation. Reuse the same number for the same URL. Each reference links to the source using its title or URL. When a source title matters to the argument, keep it in the text beside its citation number. Reserve direct inline links for companion articles in the same collection.

## Match the screen and print layouts

Agents default to A4 portrait with explicit page containers and `@page { size: A4 portrait; }`. For another format, match the containers and print rules to the requested size and orientation. If the user wants a continuous document, omit fixed page containers and forced breaks.

Agents may place page breaks while drafting to keep headings with their evidence and charts with their captions. Omit the cover unless requested. A cover uses the same size and orientation as the body, with a page break after it in a paginated report.

Before delivery, Agents inspect the report on screen and in print preview. Check the language, page size and orientation, page breaks, chart labels, colors, and static versions of interactive figures. Look for clipped content, blank pages, and stray text or controls.
