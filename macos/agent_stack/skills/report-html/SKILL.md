---
name: report-html
description: Triggers when the user needs an HTML report, presentation, or paper to present charts, formulas, experimental results, or business analysis.
---

# HTML Reports

Agents produce HTML reports mainly to present charts and formulas clearly. Common scenarios include software coding experiments, scientific experiments or findings, and business analysis, in decreasing order of likelihood.

## Choose charts that fit the data

Use simple charts for simple data and more elaborate charts for complex data. Avoid complicating simple things.

Bad: a fancy heatmap for data that a simple line chart would represent well, or forcing a naturally three-dimensional chart into an ugly two-dimensional form.

## Match interactivity to the output

Interactivity depends on the purpose of the HTML. For a web page or a presentation that replaces slides, interactive charts such as hover tooltips are a plus. If the final output is a PDF paper or exported images, interaction adds no value.

## Use any suitable tool

Agents may build the HTML with Node or any frontend tooling, use Python's standard library for scientific plotting, or even write custom software. Any approach is acceptable.

## Match titles and structure to the format

For slides or a blog, section titles may state conclusions, like news headlines about what an experiment found. If the user explicitly wants a paper format, use sections such as Abstract, Introduction, and so on.

## Paginate only when needed

A web page needs no extra pagination. For a presentation or paper export, insert page breaks as needed.

## Keep decoration minimal

Avoid headers and footers other than page numbers, because the user dislikes decoration before the content is settled. Final decoration is a separate later step, so Agents should not add everything at once. Page numbers are optional; content comes first. Headings and fonts need no special styling. Agents only need to ensure that formulas and charts typeset correctly; charts may be decorated where helpful.

## Preferred aesthetic

This skill shifts the default AI format toward the user's preferred aesthetic. For scientific reports, emphasize charts and formulas. For business analysis, follow internal templates from investment banks or the Big Four. Use the plainest decoration: a white background, no stray text, important information in the most prominent position, and a sensible layout. This reads most comfortably in the current era of abundant AI output.
