---
name: design-reference
description: Analyze real websites for reusable UI patterns and tokens without drifting into cloning. Use only for explicit design-reference requests.
---

# Design Reference

Use this skill when the user explicitly wants to reference real websites for design direction on a visual web task.

This skill is for **design research and abstraction**, not high-fidelity cloning.

## Non-Negotiable Guardrails

Never do the following:

- Reproduce a site's logo, brand name, trademarked phrase, mascot, illustration, or proprietary image asset
- Reuse marketing copy, headlines, testimonials, product claims, or pricing text with light rewrites
- Replicate a page so closely that the composition is recognizably the same product with superficial edits
- Present extracted design tokens as if they were original work without adaptation

Always do the following:

- Extract patterns, not identity
- Synthesize across multiple references when possible
- Introduce clear deviations in layout, hierarchy, copy structure, and visual emphasis
- State when a value is directly extracted vs normalized vs inferred

## When To Use

Use this skill only if at least one of these is true:

- The user explicitly says "参考优秀网站", "找设计参考", "做竞品页面研究", "拆解几个优秀案例"
- The user asks for inspiration from real websites before implementing a page
- The user gives one or more URLs and asks to analyze them for design direction

Do not auto-run this skill when the user only says vague things like:

- "借鉴一下"
- "做得高级一点"
- "像样一点"
- "优化下页面"

Those can usually be handled by normal design work without external reference analysis.

## Choose The Right Depth

Pick the lightest mode that fits the task.

### Quick

Use for:

- A single section or component
- A targeted request like hero, pricing, navbar, CTA, dashboard card
- Cases where speed matters more than exhaustive analysis

Scope:

- 1-2 references
- 1 viewport minimum, 2 if mobile matters
- Compact brief with only the relevant tokens and patterns

### Standard

Use for:

- A new landing page, marketing page, dashboard page, or meaningful redesign
- Most design-reference requests

Scope:

- 2 references, optionally 3 if they are materially different
- Desktop and mobile review
- Structured design brief and implementation guidance

### Deep

Use only if the user explicitly asks for deep research, detailed teardown, or multi-site design study.

Scope:

- 3 references max
- More detailed interaction and structural analysis
- Saved artifacts if the environment supports it

## Capability Check

Before starting, identify what tools are actually available in the current environment.

- If web search is available, use it for discovery
- If browser automation is available, use it for screenshots and runtime inspection
- If only page fetching is available, limit the analysis to structure/content/style hints you can reliably extract
- If no external tools are available, say so briefly and ask the user for URLs or proceed with a best-effort conceptual reference pass

Do not hardcode a specific tool server or browser integration name as a requirement. Use the available search/browser tools in the environment.

## Workflow

### Phase 1: Frame The Research

From the user request, identify:

- Product/site type
- Audience
- Desired tone
- Required surfaces: landing page, dashboard, docs, pricing, etc.
- Constraints: stack, accessibility, mobile priority, no heavy motion, brand colors, timeline

If the request already contains enough detail, do not stop to ask unnecessary questions.

### Phase 2: Find References

If the user supplied URLs:

- Analyze those URLs directly
- Skip search unless the user asks for additional examples

If the user did not supply URLs:

- Search for strong examples in the same category
- Prefer a small set of high-signal references over a large noisy list
- Favor relevance, quality, and feasibility over novelty for its own sake

Selection criteria:

- Same or adjacent product category
- Strong information hierarchy
- Distinct but buildable visual system
- Reasonable fit for the user's stack and time budget

Output to the user:

- List the selected references
- Give one short reason per reference

### Phase 3: Inspect The References

Inspect only what is needed for the chosen mode. Do not force a full teardown for every task.

#### 3a. Capture Views

When browser tooling is available:

- Capture desktop first
- Capture mobile if the target UI is responsive or mobile matters
- Scroll enough to inspect the main sections involved in the task

#### 3b. Extract Design Signals

Prefer role-based sampling over indiscriminate page-wide scraping.

Extract from relevant elements such as:

- Body text
- Primary heading / hero heading
- Secondary heading
- Primary CTA
- Secondary CTA
- Card or panel surface
- Navigation container
- Section wrappers
- Footer or supporting text

Capture raw values where possible:

- Font family, size, weight, line-height, letter-spacing
- Text color, background color, border color
- Border radius, shadows, padding, gap
- Container width, columns, alignment, spacing rhythm

Do not rely on "query all elements then keep the first 20 colors" as the main method. That tends to be noisy and misleading.

#### 3c. Inspect Structure

Look for:

- Section order
- Container widths
- Grid/flex patterns
- Hero composition
- Card/list patterns
- Navigation and footer structure
- Mobile adaptations

Keep this structural analysis shallow and useful. The goal is a reusable blueprint, not a perfect DOM dump.

#### 3d. Inspect Interaction

If tooling allows, inspect meaningful interactions:

- Sticky or transparent nav behavior
- Hover states for primary actions and cards
- Reveal-on-scroll usage
- Motion density and pacing
- Mobile menu behavior

If interaction cannot be verified, say it is unverified instead of guessing.

### Phase 4: Synthesize A Design Brief

Turn the findings into a **reference brief**, not a cloning spec.

The brief should include:

```markdown
## Design Reference Brief: [Project Type]

### References
- [Site A](url) — why it matters
- [Site B](url) — why it matters

### What To Borrow
- hierarchy patterns
- component ideas
- spacing rhythm
- color behavior
- motion style

### What Not To Copy
- brand identity elements
- exact copywriting structure
- signature art direction that would make the result feel derivative

### Design Tokens
| Token | Raw Extracted | Normalized | Notes |
|------|---------------|------------|-------|
| color-primary | ... | ... | extracted / normalized / inferred |
| text-body | ... | ... | ... |
| radius-card | ... | ... | ... |

### Typography
| Role | Raw Extracted | Normalized |
|------|---------------|------------|
| Hero | ... | ... |
| H2 | ... | ... |
| Body | ... | ... |
| Button | ... | ... |

### Layout Patterns
- max-width
- section spacing
- grid behavior
- hero composition
- card density

### Interaction Patterns
- verified interactions
- unverified assumptions

### Deliberate Deviations
- At least 3 ways the final implementation should differ from the references
```

Rules:

- Separate `raw extracted`, `normalized`, and `inferred`
- If a value could not be verified, mark it clearly
- Synthesize patterns across references instead of copying one source wholesale

### Phase 5: Apply To The User's Project

Treat the brief as **guidance with guardrails**, not a hard cloning constraint.

When implementing:

- Reuse the extracted principles and token ranges
- Adapt them to the user's product, content, and brand
- Keep at least 3 deliberate deviations from the references
- Avoid importing a reference's recognizable identity

If the user asked to both research and build:

- Provide a compact brief first
- Then continue into implementation without forcing an extra approval step, unless there is a major ambiguity

## Recommended Artifact Output

If the environment and repo make this practical, save research artifacts in a local folder such as:

```text
.ai/design-reference/<date>-<topic>/
```

Suggested structure:

```text
.ai/design-reference/<date>-<topic>/
  brief.md
  references.md
  references.json
  tokens.json
  layout-notes.md
  interactions.md
  screenshots/
    site-a-desktop.png
    site-a-mobile.png
    site-b-desktop.png
    site-b-mobile.png
```

Possible files:

- `references.md`
- `tokens.json`
- `layout-notes.md`
- `interactions.md`
- screenshots

Recommended file purposes:

- `brief.md`: the final synthesis used during implementation
- `references.md`: why each site was chosen and what surfaces were inspected
- `references.json`: machine-friendly metadata such as URL, category, viewport coverage, and analysis status
- `tokens.json`: normalized tokens with `raw`, `normalized`, `source`, and `confidence`
- `layout-notes.md`: hierarchy, section order, grid, density, and spacing observations
- `interactions.md`: only verified interaction findings plus clearly labeled unknowns

If saving files would be noisy or out of scope, keep the artifact inline in the conversation instead.

### Suggested JSON Shape

If you save machine-readable output, keep it simple and traceable.

`references.json`

```json
{
  "topic": "b2b-saas-landing-page",
  "mode": "standard",
  "generated_at": "2026-05-01",
  "references": [
    {
      "label": "site-a",
      "url": "https://example.com",
      "reason": "clear product hierarchy and strong CTA structure",
      "viewports": ["desktop", "mobile"],
      "status": "inspected"
    }
  ]
}
```

`tokens.json`

```json
{
  "color.primary": {
    "raw": "rgb(32, 99, 255)",
    "normalized": "oklch(0.61 0.21 260)",
    "source": "site-a primary CTA",
    "confidence": "high"
  },
  "spacing.section": {
    "raw": "96px 0",
    "normalized": "96px",
    "source": "site-b hero and feature sections",
    "confidence": "medium"
  }
}
```

## Fallback Strategy

If search fails:

- Ask the user for one or two URLs, or
- Proceed with a lighter conceptual pass and clearly label it as non-source-backed

If browser automation fails:

- Use available page fetching/reading tools
- Limit conclusions to what can actually be verified
- Mark interaction findings as unverified

If a site blocks analysis:

- Skip it and choose another reference
- Do not spend excessive time fighting anti-bot protection unless the user specifically wants that site

## Output Style

Be concise and practical.

- Lead with the chosen references
- Summarize the reusable patterns
- Call out deliberate deviations
- Avoid presenting the result as "pixel-perfect" or "clone-ready"

## Reusable Prompt Blocks

Use these blocks as internal execution scaffolding when helpful. Adapt them to the task instead of copying them mechanically into the final answer.

### Reference Selection Prompt

```text
Find 2 strong reference websites for [project type].
Prioritize:
- similar audience or product category
- strong hierarchy and usable content structure
- visual quality that is distinctive but feasible to implement
- patterns worth abstracting, not branding worth imitating

For each pick, provide:
- URL
- one-line reason
- what surface is most useful to inspect
```

### Visual Inspection Prompt

```text
Inspect this website as a design reference, not as a clone target.

Capture:
- hero composition
- navigation pattern
- typography roles
- primary and secondary CTA treatment
- section spacing rhythm
- card/list density
- footer structure

Separate findings into:
- directly observed
- likely but unverified
- do-not-copy identity elements
```

### Synthesis Prompt

```text
Synthesize the inspected references into a brief for a new project.

Output:
- reusable patterns to borrow
- brand-specific elements to avoid copying
- normalized token suggestions
- at least 3 deliberate deviations
- implementation notes scoped to the user's actual page
```

## Quick Execution Checklist

Before implementation, make sure the research output answers these questions:

- Which references were chosen, and why these instead of generic gallery picks?
- Which parts were directly verified in-browser?
- Which values are extracted vs normalized vs inferred?
- What should be borrowed?
- What must not be copied?
- How will the final design differ in at least 3 visible ways?

If those answers are missing, the research pass is incomplete.
