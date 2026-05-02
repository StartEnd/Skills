---
name: content-research
description: |
  Use this skill to research trending topics and generate platform-specific content.
  Triggers on "research [topic]", "what's new in [topic]", "content for [platform]",
  "create posts about [topic]".
  
  Trigger when user mentions:
  - 研究: "研究趋势"、"热门话题"、"最近什么火"、"内容选题"
  - 英文: "research [topic]", "what's new in", "trending topics", "content research"
  - Actions: "帮我做选题调研"、"找热门话题"、"研究一下这个方向"
  
  Supports: Reddit, X/Twitter, Discord, LinkedIn with multiple content angles per platform.
  
  NOT for: 小红书内容研究 (use xhs-research skill instead), Web SEO (use web skill).
---

# Content Research

Two-phase workflow: **Research** → **Create**

---

## Phase 1: Research

**Triggers:** `research [topic]`, `what's new in [topic]`

### 1. Search — Tool Priority Ladder

**Always try tools in this order. Only move to the next tier when the current tier can't solve the problem.**

#### Tier 1 — Platform Native（最高优先级）
Use when the query is about a **specific platform's internal data**:
- 小红书内部讨论 → `opencli xiaohongshu search`
- 知乎回答/问题 → `opencli zhihu search`
- YouTube 内容/趋势 → `opencli youtube search`
- 微信公众号文章 → `opencli weixin download`

#### Tier 2 — Tavily Search（通用全网搜索）
Use for **general web search, news, multi-source research**:
```bash
# Standard search (1-2s)
node {baseDir}/scripts/search.mjs "[topic] news" -n 5
node {baseDir}/scripts/search.mjs "[topic]" --topic news --time-range week

# Deep research (30-60s, async)
node {baseDir}/scripts/research.mjs "[deep research topic]"
```

**When to escalate from search to research:**
- Multi-faceted research questions
- Need 5+ sources with AI-generated synthesis
- Comparison or opportunity analysis tasks

#### Tier 3 — OpenCLI Web Read（静态页面）
Use when you have a **specific URL** and the page is statically rendered:
```bash
opencli web read --url "[URL]" --output memory/opencli/exports/[filename].md
```

#### Tier 4 — Playwright MCP（动态浏览器，兜底）
Use when tiers 1-3 all fail, specifically for:
- **Dynamic pages** — React/Vue/Angular rendering, infinite scroll
- **Login-gated content** — requires cookie/session
- **Click/form interactions** — buttons, dropdowns, modals
- **Screenshots** — full page or element capture
- **Anti-bot pages** — JavaScript challenge, UA detection

```bash
# Start playwright-mcp server (stdio mode)
playwright-mcp --headless --viewport-size 1280,720

# Then via MCP protocol:
# browser_navigate → browser_click/browser_type → browser_snapshot/browser_get_text
```

**Tier escalation decision tree:**
```
Is it about a specific platform's internal data?
  → YES: Tier 1 (opencli-router)
  → NO, need general web search?
      → YES: Tier 2 (tavily search)
      → NO, have a specific static URL?
          → YES: Tier 3 (opencli web read)
          → NO, need browser rendering/login/interaction/screenshot?
              → YES: Tier 4 (playwright-mcp)
```

### 2. Fetch Articles

```bash
# Preferred: tavily_extract (clean AI-optimized extraction)
node ~/.agents/skills/tavily-search/scripts/extract.mjs "[URL]"

# Fallback: opencli web read
opencli web read --url "[URL]" --output memory/opencli/exports/[filename].md
```

### 3. Filter

- **7-day cutoff** — discard older content
- Skip "what is X" explainers
- Skip price predictions / TA
- Prioritize: launches, partnerships, updates, drama, milestones

### 4. Present

```markdown
## [Topic] Research — [Date]

1. **[Headline]** - [Source] - [X days ago]
   [2-3 sentence summary]
   
2. **[Headline]** - [Source] - [X days ago]
   [2-3 sentence summary]

[up to 5 items, newest first]
```

---

## Phase 2: Content Creation

**Triggers:** `create content for [platform]`, `#3 for reddit`

### Platform Formats

#### Reddit
- Hook title (no clickbait)
- 2-4 conversational paragraphs
- Include source link
- End with discussion prompt

**Angles:**
1. **News share** — Straightforward reporting
2. **Discussion** — "What do you think..."
3. **Analysis** — Your take on implications
4. **ELI5** — Simple explanation
5. **Contrarian** — Devil's advocate

#### X/Twitter
- Under 280 chars (or thread)
- Hook first line
- Line breaks for readability

**Angles:**
1. **Breaking** — Just facts, urgency
2. **Hot take** — Engagement bait opinion
3. **Thread** — Multi-tweet breakdown
4. **Quote dunk** — React to announcement
5. **Meme** — Casual/funny

#### Discord
- Bullet lists (no tables)
- Wrap links: `<https://...>`
- Bold/CAPS for emphasis

**Angles:**
1. **Alert** — One-liner + link
2. **Summary** — Key bullets
3. **Discussion** — Ask for reactions
4. **Thread** — Detailed breakdown
5. **Meme** — Community vibe

#### LinkedIn
- Professional tone
- Lead with insight
- 3-5 short paragraphs
- End with question

**Angles:**
1. **Industry insight** — What it means
2. **Lessons** — What we learn
3. **Prediction** — Where it's heading
4. **Career** — Professional implications
5. **Case study** — Deep dive

---

## Brand Voice (Optional)

For branded content, create a `brand-config.md` file with your voice guidelines:

```markdown
# Brand: [Name]

## Voice
- [Tone descriptor]
- [Communication style]

## Avoid
- [Things not to say]

## Include
- [Required elements]
```

When generating branded content, reference your brand config for consistency.

---

## Example Session

```
User: research defi

Agent: [Returns 5 findings from past 7 days]

User: 2 for reddit

Agent: [5 Reddit angles for finding #2]

User: angle 3

Agent: [Ready-to-post content]
```
